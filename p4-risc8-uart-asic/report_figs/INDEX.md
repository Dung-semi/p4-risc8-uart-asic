# report_figs – danh mục bằng chứng

Mọi file đều do máy của bạn tạo ra (Yosys 0.62 / OpenSTA 2.7.0 / LibreLane 3.0.17), không dùng ảnh từ `~/p4-reference/reference`.
Run layout: `runs/RUN_2026-11-25_10-12-02`.

## Mô phỏng và RTL
| File | Chứng minh |
|---|---|
| B2_compile_check.txt | 6 file RTL và toàn bộ `src/*.v` compile iverilog `-g2005 -Wall` exit 0, không warning |
| B3_asm.txt | `asm8` dịch `boot_echo.asm` thành 52 lệnh; `prog_rom.v` giống hệt bản tham chiếu |
| B4_sim.txt | Mô phỏng RTL in `O K ! \r \n`, echo `A`, `z`; TEST PASSED; có đường dẫn VCD |
| B5_sim_jitter.txt | Với clock jitter (4.424–5.596 ns) chức năng vẫn đúng, TEST PASSED |
| B16_make_sim.txt | `make -n sim` và `make sim` hoạt động, TEST PASSED |

## Ràng buộc và tổng hợp
| File | Chứng minh |
|---|---|
| B7_sdc.txt | SDC 200 MHz: clock, uncertainty 0.25, I/O delay 1.0, driving cell, load, max fanout 10 |
| B8_synth_stat.txt / B8_synth_summary.txt | 1,239 cell, 14,139.8 µm², 305 flip-flop (58.5% diện tích là sequential) |
| B8_synth_check.txt | Yosys `check -assert`: 0 problems |
| schem_alu.svg (.dot) | Sơ đồ khối ALU (RTL sau `proc`) |
| schem_uart_rx_sync.svg (.dot) | Cone `w:rx_sync %ci6` của `uart_rx`: bộ đồng bộ 2 flip-flop `rx_meta → rx_sync` |

## Timing trước layout
| File | Chứng minh |
|---|---|
| B9_sta_summary.txt | Setup WNS +1.313 ns, hold WNS +0.115 ns, TIMING MET ở 200 MHz |
| B9_worst_setup_path.txt | Đường setup tệ nhất nhóm `clk` (reg→reg) và đường recovery của `rst_n` |
| B9_worst_hold_path.txt | Đường hold tệ nhất `rx_meta → rx_sync` (slack +0.115 ns) |
| B9_hold_netlist_cells.txt | Cell trong netlist ứng với hai flip-flop đồng bộ |
| B10_jitter_sweep.txt | Bảng quét uncertainty: setup fail ở 2.00 ns, hold fail ở 0.40 ns |
| B10_jitter.png (plot_jitter.py) | Đồ thị WNS theo uncertainty; slack giảm tuyến tính cho đến khi âm |

## Tương đương và gate-level
| File | Chứng minh |
|---|---|
| B11_lec.txt / B11_lec_status.txt | LEC: 306/306 proven, 0 unproven, RTL ≡ netlist |
| B12_gls.txt | Mô phỏng gate-level netlist đã tổng hợp: TEST PASSED |

## Layout và signoff
| File | Chứng minh |
|---|---|
| B13_metrics.json | Toàn bộ metric của flow (mọi corner, DRC, LVS, antenna, lint, fanout) |
| B13_flow_warnings.txt | Cảnh báo cuối flow: vi phạm setup/slew/cap chỉ ở corner ss |
| B15_signoff.txt | `signoff_summary`: ALL TARGETS MET ở corner tt |
| layout_full.png | Toàn chip từ GDSII (KLayout batch, `klayout_snap.py`) |
| layout_zoom.png | Vùng phóng to giữa chip: cell, dây nối, tap |
| or_floorplan.png | Floorplan: die và hàng cell (OpenROAD) |
| or_pdn.png | Lưới nguồn PDN |
| or_placement.png | Sau global placement |
| or_cts.png | Sau CTS (cây clock) |
| or_routing.png | Sau detailed routing |
| or_snap_*.tcl | Script Tcl tạo các ảnh OpenROAD (chạy lại được) |

## Ảnh GTKWave bạn phải tự chụp
Mở: `gtkwave ~/p4-risc8-uart-asic/sim/tb_risc8_uart.vcd` (VCD không-jitter, tạo từ `run_sim.sh`). Đổi đơn vị zoom sang ns nếu cần.

| Ảnh | Tín hiệu | Khoảng thời gian | Chứng minh |
|---|---|---|---|
| G1_st_f0.png | clk, rst_n, pc, state, tx_busy | ~150–300 ns (lệnh ST tới 0xF0 khoảng 222 ns) | CPU ghi byte vào TXDATA, `tx_busy` lên 1 |
| G2_uart_tx_frame.png | clk, uart_tx, tx_busy | quanh khung ký tự `O` (log in `O` ở 993 ns; RTL sim dùng CPB=16 nên mỗi bit = 80 ns, khung 10 bit ≈ 800 ns, khoảng ~190–993 ns) | Khung 8N1: start 0, 8 bit LSB trước (`O`=0x4F), stop 1 |
| G3_rx_A.png | uart_rx, rx_done, rx_byte, rx_valid | ~4800–5760 ns như đề bài (echo `A` được phát ở 6,588 ns) | Nhận 0x41 rồi echo lại |
| G4_full_run.png | uart_tx, uart_rx | toàn bộ 0–9,65 µs (zoom fit) | Cả chuỗi `O K ! \r \n`, rồi `A`, `z` |

Lưu ý: bản gate-level và bản chạy thật dùng CPB = 1736 (8,68 µs/bit); chỉ mô phỏng RTL dùng CPB = 16 cho nhanh.
