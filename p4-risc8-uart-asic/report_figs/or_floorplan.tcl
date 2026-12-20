proc ctl {name val} { if {[catch {gui::set_display_controls $name visible $val} e]} {puts "CTLERR $name: $e"} }
read_db /home/lekydung/p4-risc8-uart-asic/runs/RUN_2026-11-25_10-12-02/19-openroad-tapendcapinsertion/risc8_uart_top.odb
ctl "Layers/*" false
ctl "Nets/*" false
ctl "Instances/*" true
ctl "Shape types/Pins" true
ctl "Misc/Scale bar" true
gui::fit
save_image -area {-5 -5 184 195} -width 1800 /home/lekydung/p4-risc8-uart-asic/report_figs/or_floorplan.png
exit
