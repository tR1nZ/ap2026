"""Expected output of the DE1 signal distributor for variant 12."""

import argparse

SEQUENCE = (2, 3, 3, 1, 1, 1, 2, 1)
LEDS = {1: "LEDR0", 2: "LEDR7", 3: "LEDR8"}


def decode(switch_input):
    if switch_input == 0 or switch_input & (switch_input - 1):
        return "000", "off"
    step = (switch_input.bit_length() - 2) % len(SEQUENCE)
    value = SEQUENCE[step]
    return f"{1 << (value - 1):03b}", LEDS[value]


def input_code(text):
    code = int(text, 16)
    if not 0 <= code <= 255:
        raise argparse.ArgumentTypeError("D must be an eight-bit hex code")
    return code


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("D", type=input_code, help="hexadecimal switch state")
    args = parser.parse_args()
    output, led = decode(args.D)
    print(f"D={args.D:02X} Y={output} {led}")


if __name__ == "__main__":
    main()
