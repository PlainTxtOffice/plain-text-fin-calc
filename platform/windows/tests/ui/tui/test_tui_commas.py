"""Thousands commas in the terminal interface: output only, input plain."""

import asyncio

from textual.widgets import Input, RichLog, Static

from plain_text_fin_calc.adapters.history_store import load_history
from plain_text_fin_calc.application.session import CalculatorSession
from plain_text_fin_calc.config.settings import Settings
from plain_text_fin_calc.domains.calc.history import History
from plain_text_fin_calc.ui.tui.app import CalculatorApp


def _result(app):
    return str(app.query_one("#result", Static).content)


def _tape(app):
    return [line.text.rstrip() for line in app.query_one(RichLog).lines]


def test_terminal_output_and_history_show_commas(tmp_path):
    session = CalculatorSession(
        History(), Settings(decimal_places=2), tmp_path / "history.json"
    )

    async def exercise():
        app = CalculatorApp(session)
        async with app.run_test(size=(80, 24)) as pilot:
            await pilot.press(*"1234567+1000")
            assert app.query_one(Input).value == "1234567+1000"
            await pilot.press("enter")
            assert _result(app) == "Result: 1,235,567.00"
            assert _tape(app) == ["1,234,567+1,000 = 1,235,567.00"]
            await pilot.press("ctrl+q")

    asyncio.run(exercise())
    (saved,) = load_history(session.history_path).entries
    assert saved.result == "1235567"


def test_terminal_rpn_stack_shows_commas(tmp_path):
    session = CalculatorSession(
        History(), Settings(input_mode="rpn"), tmp_path / "history.json"
    )

    async def exercise():
        app = CalculatorApp(session)
        async with app.run_test(size=(80, 24)) as pilot:
            await pilot.press(
                *["space" if char == " " else char for char in "5000 2000"],
                "enter",
            )
            assert _result(app) == "Y: 5,000  X: 2,000"
            await pilot.press("ctrl+q")

    asyncio.run(exercise())


def test_terminal_without_commas_shows_plain_numbers(tmp_path):
    session = CalculatorSession(
        History(),
        Settings(commas_in_numbers=False),
        tmp_path / "history.json",
    )

    async def exercise():
        app = CalculatorApp(session)
        async with app.run_test(size=(80, 24)) as pilot:
            await pilot.press(*"1000*1000", "enter")
            assert _result(app) == "Result: 1000000"
            assert _tape(app) == ["1000*1000 = 1000000"]
            await pilot.press("ctrl+q")

    asyncio.run(exercise())
