"""Fetch quotes once per ticker, calculate EUR returns, print text or JSON."""
import argparse
import fcntl
import json
import math
import os
from pathlib import Path
from tempfile import NamedTemporaryFile
import sys
from datetime import datetime, timezone


def positive_number(value):
    number = float(value)
    if not math.isfinite(number) or number <= 0:
        raise ValueError("Prices and share counts must be positive finite numbers.")
    return number


def validate(portfolios):
    if not isinstance(portfolios, list):
        raise ValueError("Portfolios must be a list.")
    for portfolio in portfolios:
        if not isinstance(portfolio["name"], str) or not portfolio["name"].strip():
            raise ValueError("Each portfolio needs a name.")
        if not isinstance(portfolio["positions"], list):
            raise ValueError("Positions must be a list.")
        for position in portfolio["positions"]:
            if not isinstance(position["ticker"], str) or not position["ticker"].strip():
                raise ValueError("Each position needs a ticker.")
            positive_number(position["average_price"])
            positive_number(position["shares"])
    return portfolios


def read_portfolios(path):
    try:
        return validate(json.loads(path.read_text(encoding="utf-8")))
    except FileNotFoundError:
        return []


def save_portfolios(path, portfolios, original):
    # Lock the directory because replacing the JSON file changes its inode.
    directory = os.open(path.parent, os.O_RDONLY | os.O_DIRECTORY)
    try:
        fcntl.flock(directory, fcntl.LOCK_EX)
        current = read_portfolios(path)
        if current == portfolios:
            return
        if current != original:
            raise ValueError("Portfolios changed since you opened the editor. Reopen it before editing again.")
        with NamedTemporaryFile(dir=path.parent, delete=False) as temp:
            try:
                temp.write((json.dumps(portfolios, ensure_ascii=False, indent=2) + "\n").encode())
                temp.flush()
                os.replace(temp.name, path)
            finally:
                Path(temp.name).unlink(missing_ok=True)
    finally:
        os.close(directory)


def performance(value, cost, previous_value):
    return {
        "value": value,
        "profit": value - cost,
        "day_profit": value - previous_value,
        "gain": (value - cost) / cost if cost else 0,
        "day_gain": (value - previous_value) / previous_value if previous_value else 0,
    }


def build_report(portfolios, quote):
    """quote(ticker) returns (last_price, previous_close, currency)."""
    cache = {}

    def get(ticker):
        if ticker not in cache:
            cache[ticker] = quote(ticker)
        return cache[ticker]

    reports = []
    for portfolio in portfolios:
        positions = []
        value = cost = previous_value = 0
        for position in portfolio["positions"]:
            ticker = position["ticker"].strip().upper()
            try:
                price, previous_close, currency = get(ticker)
                price = positive_number(price)
                previous_close = positive_number(previous_close)
                if currency not in ("EUR", "USD"):
                    raise ValueError(f"Unsupported currency {currency}; use EUR or USD listings.")
                fx = positive_number(get("USDEUR=X")[0]) if currency == "USD" else 1
                shares = positive_number(position["shares"])
                average = positive_number(position["average_price"])
                current = price * shares * fx
                invested = average * shares * fx
                previous = previous_close * shares * fx
                positions.append({"ticker": ticker, "shares": shares, "currency": currency,
                                  "price": price, **performance(current, invested, previous)})
                value += current
                cost += invested
                previous_value += previous
            except Exception as error:
                # Never present an incomplete portfolio as a complete total.
                raise ValueError(f"{portfolio['name']} / {ticker}: {error}") from error
        reports.append({"name": portfolio["name"], "positions": positions,
                        **performance(value, cost, previous_value)})
    return reports


def terminal_report(reports, hidden=False):
    def color(value, percent=True):
        text = f"{value:+.2%}" if percent else f"{value:+.0f}€"
        return f"\033[{92 if value >= 0 else 91}m{text}\033[0m"

    return "  ".join(
        f"{p['name']}: "
        + ("" if hidden else f"{p['value']:,.0f}€ ")
        + f"({color(p['day_gain'])} | "
        + (color(p['gain']) if hidden else color(p['day_profit'], False)) + ")"
        for p in reports
    )


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--file", type=Path, default=Path(__file__).with_name("portfolios.json"))
    parser.add_argument("--portfolios", help="Use these JSON definitions for a one-off report")
    parser.add_argument("--read", action="store_true", help="Print the shared holdings without fetching quotes")
    parser.add_argument("--save", metavar="JSON", help="Save the edited holdings")
    parser.add_argument("--original", metavar="JSON", help="Holdings at the time the editor was opened")
    parser.add_argument("--json", action="store_true", help="Print data for the widget")
    parser.add_argument("--hidden", action="store_true", help="Show only percentages")
    args = parser.parse_args()
    result = {}
    try:
        if args.save is not None:
            if args.original is None:
                parser.error("--save requires --original")
            save_portfolios(args.file, validate(json.loads(args.save)), json.loads(args.original))
            return 0
        definitions = read_portfolios(args.file) if args.portfolios is None else validate(json.loads(args.portfolios))
        if args.read:
            print(json.dumps(definitions, allow_nan=False))
            return 0
        result["definitions"] = definitions

        def quote(ticker):
            import yfinance as yf

            info = yf.Ticker(ticker).fast_info
            return info["last_price"], info["previous_close"], info["currency"]

        result["portfolios"] = build_report(definitions, quote)
        result["updated"] = datetime.now(timezone.utc).isoformat()
    except Exception as error:
        result["error"] = str(error)
    if args.json:
        print(json.dumps(result, allow_nan=False))
    elif "error" in result:
        print(result["error"], file=sys.stderr)
    else:
        print(terminal_report(result["portfolios"], args.hidden))
    return 1 if "error" in result else 0


if __name__ == "__main__":
    sys.exit(main())
