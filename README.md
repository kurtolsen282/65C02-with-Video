# 65C02-with-Video
Partial design of a 65C02 system with NTSC video. The video is complete and functional except for the text mode, but that is only 3 components to be wired and some timing adjusted to accommodate the propagation delay of a 70ns EEPROM character generator.

You probably should ignore these files. They are simply the bits I have made during this holiday season to entertain my brain. This all works, but I lost motivation when it came to building up the CPU module and I never even drew the schematic in kicad. Also, note that I have never used kicad before, there are zero footprints. It was simply a wiring guide for myself.

In the end I wired it into my Ben Eater computer module that I built following his videos. This restricts the functionality of the video, however all of the video seems to work, it's just not able to do full 16,000 byte frame buffers because i wired the address lines of the video counter to fixed values instead of using a latch from the CPU side. (Contrary to Ben's World's Worst Video Card series, the CPU runs at full speed all the time. The video just uses the bus when the CPU isn't. It's fully capable of doing interesting things if you can think of things to do with a 65C02.)

All of this design is predicated on the fact that the CPU has a synchronous bus and the 65C02 does nothing meaningful during PHI2 = Low phase of the clock. So you can build a circuit entirely around VGA or NTSC timing, drive the CPU as a division of the base clock (14.3 MHz in this build), so my CPU is running at 3.58 MHz.

Features:

- 40/80 bytes per line. This allows graphics modes of 160, 320, or 640.
- 1bpp/2bpp. You can have monochrome or 4 levels of intensity (black, dark grey, light grey, white)
- Colorburst. You can enable or disable the colorburst in the raster which allows sharper text on color displays or artifact color on color displays.
- Line doubling. It can repeat the same scan line enabling 100 or 200 vertical rows. 160x100 at 16 colors is pretty nice.
- Line octupling. Is that a word? Anyway, once doubling was in place, octupling was simply another input to the VGAL. This is needed if you want to make a text mode.
- Sixteen color mode comes from using 80 bytes per line, 1 bpp, colorburst enabled, line doubling enabled. It gives a 160x100 with some variation of the colors scene in the photos. My little TV in all likelihood is not adjusted correctly, but those are colors that do not offend my eyes.

Notes:
- while the schematic shows HC muxers on the RAM module, I ended up using AHC parts. And I upgraded the RAM to 55ns SRAM since the second hand 70ns RAM was not meeting the timing requirements.
- If you wire this to a bean eater board, remember that it has a single frame buffer at $2000 and it can only do 8000 byte modes. This means you can only do frame buffers that use 8,000 bytes. While the video is capable of doing 16,000 byte frame buffers, the BE memory map does not allow it. You could replace Ben's single chip memory decoder for an ATF16V8 and cut the ROM down to 4 KB or something, reduce the address space consumed by the VIA and ACIA to only 256 bytes or even less, and then make $0000-$7FFF entirely RAM, which will give it the ability to have a 16,000 byte frame buffer at $4000-7FFF. This would let you have 80x25 text if you like. If you have a good monitor and don't mind tight fonts, you could have 106x25 when switching to a 6x7 font instead of 8x8 font.
- The .s files are various small demo programs or my version of wozmon. Copyright on that wozmon would lie with Woz, Apple, and me. Up to you if you care. 
- Ignore comments in everything. I liberally used AI to rewrite my GAL equations repeatedly as I was working my way through the timing issues related to having wide variation in propagation delays with some signals having to go through 8 or nine gates while other signals go through one.

If you look at the code, it's bad. I write this stuff with the most simplistic and literally translation from my high level pseudo-code. It's not great. Seriously, it's not great. The dots and lines in the menu in the ROM do not work. They working version of those is in dots.s. Lines are super slow. The 65C02 is just not fast and doing full 16 bit math as well as not using a cursor to track the pixel's memory location and calling out to a plot every time kills the speed.

For me, I got distracted thinking about my next homebrew build. And contemplating the slog of wiring up a new 65C02, a new gal, another acia and via, several latches, and muxes to get to the design documented in on the first page of the PDF just paled when I think of using a 68008 or 68010 as my next build and I can stop worrying about bank switching, I can move to VGA resolutions, and I won't feel like I'm violating some kind of era correct build by including CPLD or FPGA. I think I can fit the entire video subsystem in a small FPGA or large CPLD and having 1024x768x1/2bpp along with a variety of 640x400 modes and text modes as well. And possibly, given enough gates on the FPGA, DVI/HDMI output.

Most of this circuit could be adapted by changing the resistor DAC output phase, changing the 14 MHz crystal to a 25 MHz VGA crystal, and updating the VGAL for the right number of scan lines. Make line doubling permanent or the 640x400 resolution will eat all of the 65C02's RAM.
