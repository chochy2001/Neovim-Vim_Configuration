"""Browser practice page: every exercise must be solvable, and only when solved.

Runs practice/index.html in headless Chromium (python playwright). For EVERY
exercise in practice/exercises.json it checks that the page does not show it
as solved before typing, types the canonical keys into the real editor, and
requires the page to mark it correct (text, cursor and Normal mode must match
what real Neovim produced in scripts/build_practice.py).

Without playwright the browser tests are skipped with a printed reason, unless
PRACTICE_REQUIRE_BROWSER=1 (set in CI), where a missing browser is a failure.

    python -m unittest tests/test_practice.py
"""

import functools
import http.server
import json
import os
import re
import threading
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PRACTICE = ROOT / "practice"
DATA = json.loads((PRACTICE / "exercises.json").read_text(encoding="utf-8"))
EXERCISES = [ex for lesson in DATA["lessons"] for ex in lesson.get("exercises", [])]

try:
    from playwright.sync_api import sync_playwright

    HAVE_BROWSER = True
except ImportError:
    HAVE_BROWSER = False
REQUIRE_BROWSER = os.environ.get("PRACTICE_REQUIRE_BROWSER") == "1"

# Vim key notation -> Playwright key names.
SPECIAL = {
    "Esc": "Escape",
    "BS": "Backspace",
    "CR": "Enter",
    "Tab": "Tab",
    "Space": " ",
    "lt": "<",
}


def playwright_keys(keys):
    """Split "ciw<Esc>" into Playwright key presses."""
    out = []
    for token in re.findall(r"<[^<>]+>|.", keys):
        if token.startswith("<") and token.endswith(">") and len(token) > 2:
            name = token[1:-1]
            if name in SPECIAL:
                out.append(SPECIAL[name])
            elif re.fullmatch(r"C-.", name):
                out.append("Control+" + name[2])
            else:
                raise ValueError("unknown key notation " + token)
        else:
            out.append(token)
    return out


class ExerciseData(unittest.TestCase):
    def test_every_exercise_expects_normal_mode_and_has_text(self):
        self.assertGreater(len(EXERCISES), 40)
        for ex in EXERCISES:
            self.assertEqual("n", ex["expectedMode"], ex["id"])
            for field in ("titleEs", "titleEn", "hintEs", "hintEn", "keys"):
                self.assertTrue(ex[field].strip(), ex["id"] + " has no " + field)

    def test_no_exercise_starts_already_solved(self):
        for ex in EXERCISES:
            start = (ex["start"], ex["startRow"], ex["startCol"])
            goal = (ex["expectedText"], ex["expectedRow"], ex["expectedCol"])
            if not ex["checkCursor"]:
                start, goal = start[0], goal[0]
            if ex.get("requiresChange"):
                # Undo exercises: same state, but the page demands a change first.
                self.assertIn("u", ex["keys"], ex["id"])
                continue
            self.assertNotEqual(start, goal, ex["id"] + " is solved before typing")

    def test_ids_are_unique_and_exclusions_explained(self):
        ids = [ex["id"] for ex in EXERCISES]
        self.assertEqual(len(ids), len(set(ids)))
        for item in DATA["excluded"]:
            self.assertNotIn(item["id"], ids)
            self.assertTrue(item["reason"].strip())

    def test_no_em_or_en_dashes(self):
        text = (PRACTICE / "exercises.json").read_text(encoding="utf-8")
        for name in ("index.html", "app.js", "style.css"):
            text += (PRACTICE / name).read_text(encoding="utf-8")
        self.assertNotIn("\u2014", text)
        self.assertNotIn("\u2013", text)

    def test_key_notation_is_understood(self):
        for ex in EXERCISES:
            playwright_keys(ex["keys"])


def normal_commands(keys):
    """Normal-mode command tokens of a key sequence, skipping typed text.

    Text typed in Insert/Replace mode, the character after f t F T r, the
    register after " q @ and the text of / ? : commands are not commands.
    Text objects (iw, a(, ...) after an operator are returned as one token.
    """
    tokens = re.findall(r"<[^<>]+>|.", keys)
    out, i = [], 0
    visual = False  # in Visual mode an operator takes no motion (see app.js)
    def until(stop):
        nonlocal i
        while i < len(tokens) and tokens[i] not in stop:
            i += 1
        i += 1
    while i < len(tokens):
        t = tokens[i]
        i += 1
        if t in ("v", "V", "<C-v>"):
            visual = True
            out.append(t)
            continue
        if t == "<Esc>":
            visual = False
        if visual:
            if t in ("i", "a") and i < len(tokens):
                out.append(t + tokens[i])  # text object selection
                i += 1
                continue
            if t in ("o", "O"):
                out.append("v" + t)  # swap selection ends
                continue
            if t in ("d", "y", ">", "<", "x", "J", "~", "u", "U"):
                visual = False
                out.append(t)
                continue
            if t in ("c", "s", "S", "C", "R", "I", "A"):
                visual = False
                out.append(t)
                until({"<Esc>"})
                continue
        if t.isdigit() and t != "0" or (t == "0" and out and out[-1].isdigit()):
            out.append("count")
            continue
        if t in ("i", "a", "I", "A", "o", "O", "R", "s", "S", "C"):
            out.append(t)
            until({"<Esc>"})
        elif t in ("f", "t", "F", "T", "r"):
            out.append(t)
            i += 1
        elif t in ('"', "q", "@"):
            out.append(t)
            i += 1
        elif t in ("/", "?", ":"):
            out.append(t)
            until({"<CR>"})
        elif t == "g":
            out.append("g" + (tokens[i] if i < len(tokens) else ""))
            i += 1
        elif t in ("d", "c", "y", ">", "<"):
            out.append(t)
            nxt = tokens[i] if i < len(tokens) else ""
            if nxt in ("i", "a") and i + 1 < len(tokens):
                out.append(nxt + tokens[i + 1])  # text object
                i += 2
            elif nxt in ("f", "t", "F", "T"):
                out.append(nxt)
                i += 2
            elif nxt == "g":
                out.append("g" + (tokens[i + 1] if i + 1 < len(tokens) else ""))  # dgg
                i += 2
            elif nxt:
                out.append(nxt if nxt != t else t)  # motion, or doubled (dd)
                i += 1
            if t == "c":
                until({"<Esc>"})  # c leaves you typing the new text
        else:
            out.append(t)
    return out


# What each lesson may use: its own commands plus everything before it.
LESSON_COMMANDS = {
    "lesson-1": {"i", "a", "I", "A", "o", "O", "R", "<Esc>", "<BS>", "<C-w>", "<C-u>"},
    "lesson-2": {"h", "j", "k", "l", "w", "b", "e", "W", "B", "E", "ge", "0", "^", "$", "gg", "G",
                 "f", "t", "F", "T", ";", ",", "%", "{", "}", "count"},
    "lesson-3": {"x", "d", "c", "y", "p", "P", "D", "C", "J", "r", "~", ">", "<", "u", "<C-r>", ".", "s"},
    "lesson-4": {"iw", "aw", "iW", "aW", 'i"', 'a"', "i'", "a'", "i(", "a(", "i)", "a)", "i{", "a{",
                 "i[", "a[", "it", "at", "ip", "ap", "v", "V"},
    "lesson-5": {"/", "?", "n", "N", "*", "#", ":"},
    "lesson-6": {'"', "q", "@"},
}


class VisualTokens(unittest.TestCase):
    def test_visual_mode_tokens(self):
        """Visual operators take no motion; i/a are objects; o swaps ends.

        Mirrors normalCommands() in practice/app.js, where the browser test
        test_no_false_positive_open_below_by_retyping_in_visual covers it.
        """
        self.assertEqual(["gg", "V", "G", "c"], normal_commands("ggVGcone<CR>two<Esc>"))
        self.assertEqual(["v", "iw", "d"], normal_commands("viwd"))
        self.assertEqual(["v", "l", "vo", "d"], normal_commands("vlod"))
        self.assertEqual(["V", "j", "d"], normal_commands("Vjd"))
        self.assertEqual(["o"], normal_commands("otwo<Esc>"))
        self.assertEqual(["d", "w"], normal_commands("dw"))


class Progression(unittest.TestCase):
    def test_no_exercise_uses_a_command_taught_in_a_later_lesson(self):
        allowed, problems = set(), []
        for lesson in DATA["lessons"]:
            allowed |= LESSON_COMMANDS.get(lesson["id"], set())
            for ex in lesson.get("exercises", []):
                # a doubled operator (dd, cc, yy, >>) is the operator itself
                late = [t for t in normal_commands(ex["keys"]) if t not in allowed]
                if late:
                    problems.append("%s %s uses %s" % (lesson["id"], ex["id"], sorted(set(late))))
        self.assertEqual([], problems, "\n".join(problems))


class Quiet(http.server.SimpleHTTPRequestHandler):
    def log_message(self, *args):
        pass


@unittest.skipUnless(
    HAVE_BROWSER or REQUIRE_BROWSER,
    "playwright not installed: browser tests skipped (pip install playwright)",
)
class PracticePage(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        if not HAVE_BROWSER:
            raise AssertionError("PRACTICE_REQUIRE_BROWSER=1 but playwright is missing")
        handler = functools.partial(Quiet, directory=str(PRACTICE))
        cls.server = http.server.ThreadingHTTPServer(("127.0.0.1", 0), handler)
        threading.Thread(target=cls.server.serve_forever, daemon=True).start()
        cls.url = "http://127.0.0.1:%d/" % cls.server.server_address[1]
        # PRACTICE_URL tests a deployed copy (e.g. GitHub Pages) instead.
        cls.url = os.environ.get("PRACTICE_URL", cls.url)
        cls.pw = sync_playwright().start()
        cls.browser = cls.pw.chromium.launch()

    @classmethod
    def tearDownClass(cls):
        cls.browser.close()
        cls.pw.stop()
        cls.server.shutdown()
        cls.server.server_close()

    def open_exercise(self, page, ex):
        """Open the lesson of `ex` from the sidebar and focus its editor."""
        page.click('.sidebar-ex-btn[data-ex-id="%s"]' % ex["id"])
        content = page.locator("#cm-%s .cm-content" % ex["id"])
        content.wait_for(timeout=10_000)
        page.wait_for_function(
            "id => !!document.querySelector('#mode-' + id + ' .mode-pill')", arg=ex["id"]
        )
        # Focus without clicking: a click would move the cursor. Then wait for
        # CodeMirror to report focus and for the Vim layer to finish setting up.
        content.evaluate("el => el.focus()")
        page.locator("#cm-%s .cm-editor.cm-focused" % ex["id"]).wait_for(timeout=5_000)
        page.wait_for_timeout(150)

    def solved(self, page, ex):
        return page.locator("#ok-%s" % ex["id"]).is_visible()

    def test_every_exercise_is_solved_by_its_keys_and_not_before(self):
        context = self.browser.new_context()
        page = context.new_page()
        errors, remote_scripts = [], []
        page.on("pageerror", lambda error: errors.append(str(error)))
        page.on(
            "request",
            lambda request: remote_scripts.append(request.url)
            if request.resource_type == "script" and not request.url.startswith(self.url)
            else None,
        )
        page.goto(self.url)
        page.wait_for_selector(".sidebar-ex-btn", timeout=15_000)
        failures = []
        for ex in EXERCISES:
            self.open_exercise(page, ex)
            if self.solved(page, ex):
                failures.append(ex["id"] + ": shown as solved before typing")
                continue
            for key in playwright_keys(ex["keys"]):
                page.keyboard.press(key)
            try:
                page.locator("#ok-%s" % ex["id"]).wait_for(state="visible", timeout=2_000)
            except Exception:
                pos = page.locator("#mode-%s .cursor-pos" % ex["id"]).inner_text()
                failures.append("%s: keys %r not accepted (cursor %s)" % (ex["id"], ex["keys"], pos))
        context.close()
        self.assertEqual([], failures, "\n".join(failures))
        self.assertEqual([], errors, "JavaScript errors while practising")
        # CodeMirror is one local bundle: a CDN mix loaded two copies of
        # @codemirror/state and broke every edit.
        self.assertEqual([], remote_scripts)

    def test_undo_exercises_need_a_real_change(self):
        context = self.browser.new_context()
        page = context.new_page()
        page.goto(self.url)
        page.wait_for_selector(".sidebar-ex-btn", timeout=15_000)
        undo = [ex for ex in EXERCISES if ex.get("requiresChange")]
        self.assertTrue(undo)
        for ex in undo:
            self.open_exercise(page, ex)
            # Moving away and back returns to the start (= goal) without editing.
            for key in ("l", "h", "j", "k"):
                page.keyboard.press(key)
            page.wait_for_timeout(150)
            self.assertFalse(self.solved(page, ex), ex["id"] + " solved without a change")
        context.close()

    def fresh_page(self, **options):
        page = self.browser.new_context(**options).new_page()
        page.goto(self.url)
        page.wait_for_selector(".sidebar-ex-btn", timeout=15_000)
        return page

    def test_every_lesson_opens_from_the_sidebar(self):
        page = self.fresh_page()
        for lesson in DATA["lessons"]:
            page.click('.sidebar-lesson-title[data-lesson-id="%s"]' % lesson["id"])
            heading = page.locator(".main-content .lesson-header h2").inner_text()
            self.assertEqual(lesson["titleEs"], heading)
            cards = page.locator(".main-content .exercise-card").count()
            self.assertEqual(len(lesson.get("exercises", [])), cards, lesson["id"])
            if not cards:
                self.assertGreater(len(page.locator(".main-content").inner_text()), 200, lesson["id"])
        page.context.close()

    def test_cheat_sheet_search_filters_rows(self):
        page = self.fresh_page()
        page.click('.sidebar-lesson-title[data-lesson-id="lesson-8"]')
        rows = page.locator(".shortcut-row")
        total = rows.count()
        self.assertGreater(total, 10)
        page.fill(".cheatsheet-search", "harpoon")
        page.wait_for_timeout(100)
        visible = [r for r in rows.all() if r.is_visible()]
        self.assertTrue(visible)
        self.assertLess(len(visible), total)
        for row in visible:
            self.assertIn("harpoon", row.inner_text().lower())
        page.context.close()

    def test_progress_reset_and_language(self):
        page = self.fresh_page()
        ex = next(e for e in EXERCISES if e["id"] == "kata-x")
        self.open_exercise(page, ex)
        page.keyboard.press("x")
        page.locator("#ok-kata-x").wait_for(state="visible", timeout=2_000)
        page.reload()
        page.wait_for_selector(".sidebar-ex-btn")
        done = page.get_attribute('.sidebar-ex-btn[data-ex-id="kata-x"]', "class")
        self.assertIn("done", done, "progress was not saved")
        # Reset restores the start text and the exercise can be solved again.
        self.open_exercise(page, ex)
        card = page.locator('[data-exercise-id="kata-x"]')
        card.get_by_role("button", name="Reiniciar").click()
        self.assertEqual(ex["start"], page.locator("#cm-kata-x .cm-content").inner_text())
        page.click("#btn-lang")
        self.assertIn("Lesson", page.locator(".sidebar").inner_text())
        self.assertEqual(1, card.get_by_role("button", name="Reset").count())
        page.click("#btn-lang")
        self.assertIn("Lección", page.locator(".sidebar").inner_text())
        page.context.close()

    def test_hash_opens_a_lesson_for_links_from_the_slides(self):
        page = self.browser.new_context().new_page()
        page.goto(self.url + "#lesson-3")
        page.wait_for_selector(".sidebar-ex-btn", timeout=15_000)
        lesson = next(l for l in DATA["lessons"] if l["id"] == "lesson-3")
        self.assertEqual(lesson["titleEs"], page.locator(".main-content .lesson-header h2").inner_text())
        page.evaluate("location.hash = '#lesson-7'")
        page.wait_for_timeout(200)
        self.assertIn("terminal", page.locator(".main-content").inner_text().lower())
        page.context.close()

    def test_lessons_go_from_less_to_more(self):
        # Every lesson is numbered in order and the route ends in the config.
        ids = [l["id"] for l in DATA["lessons"]]
        self.assertEqual(["lesson-%d" % n for n in range(1, len(ids) + 1)], ids)
        self.assertTrue(DATA["lessons"][0]["exercises"], "the route starts practising")
        self.assertIn("configur", DATA["lessons"][-1]["titleEs"].lower())

    def test_language_switch_keeps_editors_working(self):
        page = self.fresh_page()
        page.click("#btn-lang")
        ex = next(e for e in EXERCISES if e["id"] == "kata-x")
        self.open_exercise(page, ex)
        self.assertEqual(ex["titleEn"], page.locator('[data-exercise-id="kata-x"] .ex-title').inner_text())
        page.keyboard.press("x")
        page.locator("#ok-kata-x").wait_for(state="visible", timeout=2_000)
        page.context.close()

    def test_progress_bar_is_shown_and_advances(self):
        page = self.fresh_page()
        fill = page.locator(".progress-bar-wrap .progress-bar-fill")
        self.assertEqual(1, fill.count(), "progress bar missing")
        self.assertEqual("0/%d" % len(EXERCISES), fill.get_attribute("title"))
        self.open_exercise(page, next(e for e in EXERCISES if e["id"] == "kata-x"))
        page.keyboard.press("x")
        page.wait_for_timeout(200)
        self.assertEqual("1/%d" % len(EXERCISES), page.locator(".progress-bar-fill").get_attribute("title"))
        page.context.close()

    def test_pending_operator_is_not_a_solution(self):
        # The cursor already sits on the goal while `d` waits for a motion.
        page = self.fresh_page()
        ex = next(e for e in EXERCISES if e["id"] == "paragraph-next")
        self.open_exercise(page, ex)
        page.keyboard.press("}")
        page.locator("#ok-paragraph-next").wait_for(state="visible", timeout=2_000)
        page.context.close()
        page = self.fresh_page()
        self.open_exercise(page, ex)
        page.keyboard.press("d")
        # A click moves the cursor onto the goal while d still waits.
        page.locator("#cm-paragraph-next .cm-line").nth(ex["expectedRow"]).click()
        page.wait_for_timeout(200)
        self.assertFalse(self.solved(page, ex), "marked solved while d was pending")
        page.context.close()

    def test_phone_width_has_no_horizontal_scroll(self):
        page = self.fresh_page(viewport={"width": 375, "height": 740})
        self.assertFalse(page.evaluate("document.documentElement.scrollWidth > innerWidth"))
        page.click('.sidebar-lesson-title[data-lesson-id="lesson-8"]')
        self.assertFalse(
            page.evaluate("document.documentElement.scrollWidth > innerWidth"),
            "cheat sheet overflows at phone width",
        )
        page.context.close()

    def test_wrong_keys_are_not_accepted(self):
        context = self.browser.new_context()
        page = context.new_page()
        page.goto(self.url)
        page.wait_for_selector(".sidebar-ex-btn", timeout=15_000)
        checked = 0
        for ex in EXERCISES[:10]:
            self.open_exercise(page, ex)
            # Half of the solution never reaches the goal state.
            keys = playwright_keys(ex["keys"])
            for key in keys[: max(1, len(keys) // 2)]:
                page.keyboard.press(key)
            page.keyboard.press("Escape")
            page.wait_for_timeout(150)
            if self.solved(page, ex):
                # Only legitimate if half the keys already produce the goal.
                continue
            checked += 1
        context.close()
        self.assertGreaterEqual(checked, 5, "too few exercises rejected a partial solution")

    def test_success_message_is_live_region(self):
        """success-msg must have role='status' so screen readers announce the solve."""
        page = self.fresh_page()
        ex = next(e for e in EXERCISES if e["id"] == "kata-x")
        self.open_exercise(page, ex)
        role = page.get_attribute("#ok-kata-x", "role")
        self.assertEqual("status", role, "success-msg must have role='status' for screen readers")
        page.context.close()

    def test_progress_bar_is_progressbar_role(self):
        """Progress bar must have role='progressbar' with ARIA value attributes."""
        page = self.fresh_page()
        role = page.get_attribute(".progress-bar-wrap", "role")
        self.assertEqual("progressbar", role)
        value_max = page.get_attribute(".progress-bar-wrap", "aria-valuemax")
        self.assertEqual(str(len(EXERCISES)), value_max, "aria-valuemax must equal total exercises")
        value_now = page.get_attribute(".progress-bar-wrap", "aria-valuenow")
        self.assertEqual("0", value_now, "fresh page must start at 0")
        page.context.close()

    def test_solution_button_has_aria_expanded(self):
        """Solution toggle button must manage aria-expanded correctly."""
        page = self.fresh_page()
        ex = next(e for e in EXERCISES if e["id"] == "kata-x")
        self.open_exercise(page, ex)
        card = page.locator('[data-exercise-id="kata-x"]')
        # Initially collapsed
        btn = card.get_by_role("button", name="Ver solucion").or_(
            card.get_by_role("button", name="Ver solución")
        )
        self.assertEqual("false", btn.get_attribute("aria-expanded"),
                         "solution button must start with aria-expanded=false")
        # After clicking, expanded
        btn.click()
        page.wait_for_timeout(100)
        expanded_btn = card.locator("[aria-expanded='true']")
        self.assertEqual(1, expanded_btn.count(), "button must set aria-expanded=true when open")
        # After clicking again, collapsed
        expanded_btn.click()
        page.wait_for_timeout(100)
        self.assertEqual(0, card.locator("[aria-expanded='true']").count(),
                         "button must set aria-expanded=false when closed")
        page.context.close()

    def test_next_button_in_success_message(self):
        """After solving, a next-exercise button must appear and scroll to the next card."""
        # Find kata-x and its next exercise in the same lesson
        kata_lesson = next(
            l for l in DATA["lessons"]
            if any(e["id"] == "kata-x" for e in l.get("exercises", []))
        )
        lesson_exercises = kata_lesson.get("exercises", [])
        idx = next(i for i, e in enumerate(lesson_exercises) if e["id"] == "kata-x")
        next_ex_id = lesson_exercises[idx + 1]["id"]

        page = self.fresh_page()
        ex = next(e for e in EXERCISES if e["id"] == "kata-x")
        self.open_exercise(page, ex)
        page.keyboard.press("x")
        page.locator("#ok-kata-x").wait_for(state="visible", timeout=2_000)

        card = page.locator('[data-exercise-id="kata-x"]')
        next_btn = card.locator(".btn-next")
        self.assertEqual(1, next_btn.count(), "next button must appear in success message after solving")

        next_btn.click()
        page.wait_for_timeout(400)
        next_card = page.locator('[data-exercise-id="%s"]' % next_ex_id)
        self.assertTrue(next_card.is_visible(), "next exercise card must be in view after clicking next")
        page.context.close()

    def test_success_animation_class_added_on_solve(self):
        """Newly solved exercise must have the animate class for the CSS entrance animation."""
        page = self.fresh_page()
        ex = next(e for e in EXERCISES if e["id"] == "kata-x")
        self.open_exercise(page, ex)
        # Before solving: no animate class
        has_animate_before = page.locator("#ok-kata-x.animate").count()
        self.assertEqual(0, has_animate_before, "animate class must not be set before solving")
        page.keyboard.press("x")
        page.locator("#ok-kata-x").wait_for(state="visible", timeout=2_000)
        has_animate_after = page.locator("#ok-kata-x.animate").count()
        self.assertEqual(1, has_animate_after, "animate class must be added when newly solved")
        page.context.close()


    # ------------------------------------------------------------------
    # Bug 1: false-positive prevention (token verification)
    # ------------------------------------------------------------------

    def test_no_false_positive_counted_gg_via_jjj(self):
        """counted-gg must NOT be marked solved when reaching goal row via jjj."""
        ex = next((e for e in EXERCISES if e["id"] == "counted-gg"), None)
        if ex is None:
            self.skipTest("counted-gg not found in exercises.json")
        page = self.fresh_page()
        self.open_exercise(page, ex)
        # 3 j presses land on the same goal row but without using 3gg + j.
        for _ in range(3):
            page.keyboard.press("j")
        page.wait_for_timeout(400)
        self.assertFalse(
            self.solved(page, ex),
            "counted-gg was marked solved via jjj (false positive)",
        )
        page.context.close()

    def test_no_false_positive_counted_gg_via_G(self):
        """counted-gg must NOT be marked solved when reaching goal row via G."""
        ex = next((e for e in EXERCISES if e["id"] == "counted-gg"), None)
        if ex is None:
            self.skipTest("counted-gg not found in exercises.json")
        page = self.fresh_page()
        self.open_exercise(page, ex)
        page.keyboard.press("G")
        page.wait_for_timeout(400)
        self.assertFalse(
            self.solved(page, ex),
            "counted-gg was marked solved via G (false positive)",
        )
        page.context.close()

    def test_token_hint_shown_on_wrong_path(self):
        """Token hint must be visible when goal state is reached by wrong keys."""
        ex = next((e for e in EXERCISES if e["id"] == "counted-gg"), None)
        if ex is None:
            self.skipTest("counted-gg not found in exercises.json")
        page = self.fresh_page()
        self.open_exercise(page, ex)
        for _ in range(3):
            page.keyboard.press("j")
        page.wait_for_timeout(400)
        hint = page.locator("#token-hint-%s" % ex["id"])
        self.assertTrue(
            hint.is_visible(),
            "token hint must be visible when goal is reached via wrong keys",
        )
        page.context.close()

    def test_token_hint_hidden_after_reset(self):
        """Token hint must be cleared after the exercise is reset."""
        ex = next((e for e in EXERCISES if e["id"] == "counted-gg"), None)
        if ex is None:
            self.skipTest("counted-gg not found in exercises.json")
        page = self.fresh_page()
        self.open_exercise(page, ex)
        for _ in range(3):
            page.keyboard.press("j")
        page.wait_for_timeout(400)
        card = page.locator('[data-exercise-id="counted-gg"]')
        card.get_by_role("button", name="Reiniciar").click()
        page.wait_for_timeout(300)
        hint = page.locator("#token-hint-%s" % ex["id"])
        self.assertFalse(
            hint.is_visible(),
            "token hint must be hidden after the exercise is reset",
        )
        page.context.close()

    def test_correct_keys_still_solve_counted_gg(self):
        """The official solution 3ggj must still solve counted-gg after the fix."""
        ex = next((e for e in EXERCISES if e["id"] == "counted-gg"), None)
        if ex is None:
            self.skipTest("counted-gg not found in exercises.json")
        page = self.fresh_page()
        self.open_exercise(page, ex)
        for key in playwright_keys(ex["keys"]):
            page.keyboard.press(key)
        page.locator("#ok-%s" % ex["id"]).wait_for(state="visible", timeout=3_000)
        self.assertTrue(self.solved(page, ex), "counted-gg not solved by its own keys")
        page.context.close()

    def test_no_false_positive_open_below_by_retyping_in_visual(self):
        """open-below teaches `o`: rewriting the buffer with VGc must not count.

        The tokenizer used to read the first typed letter after a Visual `c`
        as a motion, so typing "one" made it see the taught `o` command.
        """
        ex = next(e for e in EXERCISES if e["id"] == "open-below")
        page = self.fresh_page()
        self.open_exercise(page, ex)
        for key in ["g", "g", "V", "G", "c", "o", "n", "e", "Enter", "t", "w", "o",
                    "Escape", "g", "g", "0", "j", "l", "l"]:
            page.keyboard.press(key)
        page.wait_for_timeout(400)
        self.assertEqual("2:3", page.locator("#mode-open-below .cursor-pos").inner_text(),
                         "the cheat must reach the goal state for this test to mean anything")
        self.assertFalse(self.solved(page, ex), "open-below solved without `o` (false positive)")
        page.context.close()


# ---------------------------------------------------------------------------
# Feature 2: locked lessons teaser
# ---------------------------------------------------------------------------

import copy
import shutil
import tempfile


@unittest.skipUnless(
    HAVE_BROWSER or REQUIRE_BROWSER,
    "playwright not installed: browser tests skipped (pip install playwright)",
)
class LockedLessonsPage(unittest.TestCase):
    ACADEMY_URL = "https://academy.capdesis.com/cursos/vim-mejora-velocidad-codificar"
    UNLOCK_COUNT = 2  # lessons 1 and 2 remain open; rest are locked

    @classmethod
    def setUpClass(cls):
        if not HAVE_BROWSER:
            raise AssertionError("PRACTICE_REQUIRE_BROWSER=1 but playwright is missing")

        # Build teaser data: replace lessons after UNLOCK_COUNT with locked objects.
        teaser = copy.deepcopy(DATA)
        teaser["academy_url"] = cls.ACADEMY_URL
        for i, lesson in enumerate(teaser["lessons"]):
            if i >= cls.UNLOCK_COUNT:
                teaser["lessons"][i] = {
                    "id": lesson["id"],
                    "titleEs": lesson.get("titleEs", ""),
                    "titleEn": lesson.get("titleEn", ""),
                    "locked": True,
                    "exercise_count": len(lesson.get("exercises", [])),
                }
        cls.teaser_data = teaser

        # Write a practice copy with the teaser exercises.json.
        cls.tmpdir = Path(tempfile.mkdtemp()) / "practice"
        shutil.copytree(str(PRACTICE), str(cls.tmpdir))
        (cls.tmpdir / "exercises.json").write_text(
            json.dumps(teaser), encoding="utf-8"
        )

        handler = functools.partial(Quiet, directory=str(cls.tmpdir))
        cls.server = http.server.ThreadingHTTPServer(("127.0.0.1", 0), handler)
        threading.Thread(target=cls.server.serve_forever, daemon=True).start()
        cls.url = "http://127.0.0.1:%d/" % cls.server.server_address[1]

        cls.pw = sync_playwright().start()
        cls.browser = cls.pw.chromium.launch()

    @classmethod
    def tearDownClass(cls):
        cls.browser.close()
        cls.pw.stop()
        cls.server.shutdown()
        cls.server.server_close()
        shutil.rmtree(str(cls.tmpdir.parent), ignore_errors=True)

    def fresh_page(self, **options):
        ctx = self.browser.new_context(**options)
        page = ctx.new_page()
        errors = []
        page.on("pageerror", lambda e: errors.append(str(e)))
        page.goto(self.url)
        page.wait_for_selector(".sidebar-lesson-title", timeout=15_000)
        return page, errors

    def test_locked_lesson_sidebar_has_lock_class(self):
        """Locked lesson titles must carry the .locked class."""
        page, _ = self.fresh_page()
        locked = page.locator('.sidebar-lesson-title.locked[data-lesson-id="lesson-3"]')
        self.assertEqual(1, locked.count(), "lesson-3 must have .locked class on its title button")
        page.context.close()

    def test_locked_lesson_sidebar_has_lock_icon(self):
        """Locked lesson entries must show a lock icon element."""
        page, _ = self.fresh_page()
        icon = page.locator(
            '.sidebar-lesson-title[data-lesson-id="lesson-3"] .sidebar-lock-icon'
        )
        self.assertEqual(1, icon.count(), "locked lesson title must contain a .sidebar-lock-icon")
        page.context.close()

    def test_locked_lesson_shows_cta(self):
        """Clicking a locked lesson must render the CTA card, not an exercise list."""
        page, errors = self.fresh_page()
        page.click('.sidebar-lesson-title[data-lesson-id="lesson-3"]')
        page.wait_for_timeout(400)
        cta = page.locator(".locked-lesson-cta")
        self.assertEqual(1, cta.count(), "locked lesson must render a .locked-lesson-cta card")
        # Must mention Academy
        self.assertIn("Academy", cta.inner_text())
        self.assertEqual([], errors, "JS errors on locked lesson page: " + str(errors))
        page.context.close()

    def test_locked_lesson_cta_has_academy_link(self):
        """CTA card link must point to the academy_url from exercises.json."""
        page, _ = self.fresh_page()
        page.click('.sidebar-lesson-title[data-lesson-id="lesson-3"]')
        page.wait_for_timeout(400)
        link = page.locator(".locked-lesson-cta .btn-academy")
        self.assertEqual(1, link.count(), "CTA must have a .btn-academy link")
        href = link.get_attribute("href")
        self.assertEqual(self.ACADEMY_URL, href, "CTA link href must equal academy_url")
        page.context.close()

    def test_locked_lesson_cta_mentions_exercise_count(self):
        """CTA body must mention the number of exercises for the locked lesson."""
        page, _ = self.fresh_page()
        page.click('.sidebar-lesson-title[data-lesson-id="lesson-3"]')
        page.wait_for_timeout(400)
        cta = page.locator(".locked-lesson-cta")
        body_text = cta.inner_text()
        expected_count = str(self.teaser_data["lessons"][2]["exercise_count"])
        self.assertIn(expected_count, body_text, "CTA must mention the exercise count")
        page.context.close()

    def test_progress_bar_ignores_locked_lessons(self):
        """Progress bar max must only count exercises from unlocked lessons."""
        page, _ = self.fresh_page()
        unlocked_total = sum(
            len(l.get("exercises", []))
            for l in self.teaser_data["lessons"]
            if not l.get("locked")
        )
        value_max = page.get_attribute(".progress-bar-wrap", "aria-valuemax")
        self.assertEqual(
            str(unlocked_total),
            value_max,
            "progress bar aria-valuemax must count only unlocked exercises",
        )
        page.context.close()

    def test_no_js_errors_navigating_locked_lessons(self):
        """No JS errors when navigating between locked and unlocked lessons."""
        page, errors = self.fresh_page()
        for lesson in self.teaser_data["lessons"]:
            btn = page.locator('.sidebar-lesson-title[data-lesson-id="%s"]' % lesson["id"])
            if btn.count():
                btn.click()
                page.wait_for_timeout(200)
        self.assertEqual([], errors, "JS errors while navigating locked lessons")
        page.context.close()

    def test_unlocked_lessons_unaffected_by_locked_data(self):
        """Unlocked lessons must still show exercise cards when data has locked lessons."""
        page, errors = self.fresh_page()
        # Lesson 1 is unlocked; it must still render exercise cards
        page.click('.sidebar-lesson-title[data-lesson-id="lesson-1"]')
        page.wait_for_selector(".exercise-card", timeout=10_000)
        cards = page.locator(".exercise-card").count()
        expected = len(
            next(l for l in self.teaser_data["lessons"] if l["id"] == "lesson-1").get(
                "exercises", []
            )
        )
        self.assertEqual(expected, cards, "lesson-1 must still show all its exercise cards")
        self.assertEqual([], errors, "JS errors on unlocked lesson with teaser data")
        page.context.close()


if __name__ == "__main__":
    unittest.main()
