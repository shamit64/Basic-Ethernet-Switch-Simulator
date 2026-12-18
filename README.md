# Basic Ethernet Switch Simulator

[![CI](https://github.com/shamit64/Basic-Ethernet-Switch-Simulator/actions/workflows/ci.yml/badge.svg)](https://github.com/shamit64/Basic-Ethernet-Switch-Simulator/actions/workflows/ci.yml)

A small Ethernet switch simulator written in C. It shows how a real switch decides where each frame goes: it learns which MAC address lives on which port, forwards frames to known destinations, floods unknown and broadcast frames, and drops frames whose destination is on the port they came from.

![Simulator session in Windows Terminal](docs/demo.png)

## Features

- **MAC learning:** records the sender's MAC address and port for every frame, and updates it if a device moves to another port
- **Forwarding:** sends a frame only to the port where the destination is known to be
- **Flooding:** sends unknown-destination and broadcast (`FF:FF:FF:FF:FF:FF`) frames to every port except the one they came in on
- **Filtering:** drops a frame when the destination is on the same port as the sender
- **MAC address table** you can print at any time
- **Input checks:** rejects malformed MAC addresses and ports outside 1–4, and accepts lower-case MACs

## How a switch handles each frame

```
frame arrives on port P
        │
        ▼
learn: source MAC → port P
        │
        ▼
destination broadcast or unknown? ── yes ──► flood to every port except P
        │ no
        ▼
destination on port P? ── yes ──► drop the frame
        │ no
        ▼
forward to the destination's port
```

## How to run

You need a C compiler such as GCC (on Windows, [MinGW-w64](https://www.mingw-w64.org/) or [MSYS2](https://www.msys2.org/)).

```bash
git clone https://github.com/shamit64/Basic-Ethernet-Switch-Simulator.git
cd Basic-Ethernet-Switch-Simulator
gcc -Wall -O2 switch_simulator.c -o switch_simulator
```

Then start it:

```bash
# Windows
switch_simulator.exe

# Linux / macOS
./switch_simulator
```

### Commands

| Command | What it does |
|---|---|
| `s` | Send a frame: enter the source MAC, destination MAC and source port (1–4) |
| `m` | Show the MAC address table |
| `q` | Quit |

### Example session

```text
Enter command: s
Enter source MAC (XX:XX:XX:XX:XX:XX): AA:AA:AA:00:00:01
Enter destination MAC (XX:XX:XX:XX:XX:XX or FF:FF:FF:FF:FF:FF for broadcast): BB:BB:BB:00:00:02
Enter source port (1-4): 1
Learned new MAC AA:AA:AA:00:00:01 at Port 1
Broadcast frame from Port 1 to all ports except source
Forwarding to Port 2
Forwarding to Port 3
Forwarding to Port 4
```

## Running the tests

The test script feeds scripted input to the simulator and checks the output (12 checks, including bad input):

```bash
gcc -Wall -O2 switch_simulator.c -o switch_simulator
./tests/run_tests.sh ./switch_simulator
```

GitHub Actions builds the program with all warnings treated as errors and runs these tests on every push.

## Project structure

```
Basic-Ethernet-Switch-Simulator/
├── switch_simulator.c      # the simulator
├── tests/
│   └── run_tests.sh        # scripted input/output tests
├── docs/
│   └── demo.png
├── .github/workflows/ci.yml
├── LICENSE
└── README.md
```

## Future enhancements

- MAC address aging (forget entries that haven't been seen for a while)
- Configurable number of ports
- VLAN support
- A graphical view of frames moving between ports

## License

MIT, see [LICENSE](LICENSE).
