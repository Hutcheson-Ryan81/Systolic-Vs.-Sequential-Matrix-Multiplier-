# Hypothetical 100 MHz clock; NOT a measured hardware clock or signoff.
create_clock -name clk -period 10.000 [get_ports {clk}]

# Example 2 ns max input/output delays; replace with board/system delays
# when doing real FPGA integration. Reset excluded from synchronous timing.
set data_inputs [remove_from_collection [all_inputs] [get_ports {clk rst_n}]]
set_input_delay  -clock clk -max 2.000 $data_inputs
set_input_delay  -clock clk -min 0.000 $data_inputs
set_output_delay -clock clk -max 2.000 [all_outputs]
set_output_delay -clock clk -min 0.000 [all_outputs]
set_false_path -from [get_ports {rst_n}]
derive_clock_uncertainty
