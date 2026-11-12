# Quest: none
# Start a quest with: ./q new <rank> <id>

"""Describe what this quest builds in one line."""


def main() -> None:
    print("Hello, hunter.")


def test_main(capsys) -> None:  # tests live next to the code; ./q test runs them
    main()
    assert "hunter" in capsys.readouterr().out


if __name__ == "__main__":
    main()
