proc ctl {name val} { if {[catch {gui::set_display_controls $name visible $val} e]} {puts "CTLERR $name: $e"} }
read_db /home/lekydung/p4-risc8-uart-asic/runs/RUN_2026-11-25_10-12-02/35-openroad-cts/risc8_uart_top.odb
ctl "Instances/*" false
ctl "Instances/StdCells/Sequential" true
ctl "Nets/*" false
ctl "Nets/Clock" true
ctl "Misc/Scale bar" true
select -type Net -name clknet* -highlight 0
gui::fit
save_image -area {-5 -5 184 195} -width 1800 /home/lekydung/p4-risc8-uart-asic/report_figs/or_cts.png
exit
