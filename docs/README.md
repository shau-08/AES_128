# Engineering Documentation

This folder documents the design from algorithm-level reasoning through RTL structure, verification, and the planned FPGA toolflow. It is intended to make the implementation understandable and reviewable—not just to describe the folder names.

## Recommended reading paths

**For a quick technical review**
1. [Project map and signal conventions](00-project-map.md)
2. [RTL file-by-file walkthrough](02-rtl-file-by-file.md)
3. [Verification evidence](04-verification-and-test-results.md)

**For the mathematical design**
1. [AES-128 fundamentals](01-aes-128-fundamentals.md)
2. [GF(2⁸), MixColumns, and InvMixColumns derivations](03-gf256-and-mixcolumns-derivations.md)

**For implementation planning and design review**
1. [Vivado, timing, and FPGA roadmap](05-toolflow-and-fpga-roadmap.md)
2. [Design decisions and engineering notes](06-design-decisions-and-engineering-notes.md)
3. [Project status and evidence checklist](PROJECT_STATUS.md)
4. [Demo and interview guide](DEMO_AND_INTERVIEW_GUIDE.md)
5. [References](REFERENCES.md)

## Documentation convention

The documents distinguish three categories:

- **Implemented:** behavior visible in the checked-in RTL.
- **Verified:** behavior exercised by the recorded simulation testbench.
- **Planned:** work that has not yet been completed or measured.

This distinction is deliberate. Do not present a planned FPGA, timing, area, power, or throughput result as a measured project result.
