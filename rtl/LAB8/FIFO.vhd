
library IEEE;
	use IEEE.STD_LOGIC_1164.ALL;
	use IEEE.NUMERIC_STD.ALL;

entity FIFO is
	Generic(
		FIFO_WIDTH : integer := 8;
		FIFO_DEPTH : integer := 16
	);
	Port(
		reset 	: in std_logic;
		clk 	: in std_logic;

		din 	: in std_logic_vector(FIFO_WIDTH-1 DOWNTO 0);
		dout 	: out std_logic_vector(FIFO_WIDTH-1 DOWNTO 0);

		rd_en 	: in std_logic;
		wr_en 	: in std_logic;

		full 	: out std_logic;
		empty 	: out std_logic
	);
end FIFO;

architecture Behavioral of FIFO is

	type memory_type is array (0 TO FIFO_DEPTH-1) of std_logic_vector(din'RANGE);
	signal memory : memory_type := (others => (others => '0'));

	signal read_pointer, write_pointer 	: integer range 0 TO FIFO_DEPTH-1 := 0;
	signal count_word 					: integer range 0 TO FIFO_DEPTH := 0;

	signal full_int, empty_int 	: std_logic;

	signal do_write, do_read 	: std_logic;

begin
	full_int 	<= '1' when count_word = FIFO_DEPTH else '0';
	empty_int 	<= '1' when count_word = 0 else '0';

	full 	<= full_int;
	empty 	<= empty_int;

	do_write 	<= wr_en and not full_int;
	do_read 	<= rd_en and not empty_int;

	process (reset, clk)
	begin
		if reset = '1' then
			read_pointer 	<= 0;
			write_pointer 	<= 0;
			count_word 		<= 0;
			dout 			<= (others => '0');

		elsif rising_edge(clk) then

			if do_write = '1' and do_read = '0' then
				count_word <= count_word + 1;
			elsif do_write = '0' and do_read = '1' then
				count_word <= count_word - 1;
			end if;

			if do_write = '1' then
				if write_pointer = FIFO_DEPTH-1 then
					write_pointer <= 0;
				else
					write_pointer <= write_pointer + 1;
				end if;
			end if;

			if do_read = '1' then
				if read_pointer = FIFO_DEPTH-1 then
					read_pointer <= 0;
				else
					read_pointer <= read_pointer + 1;
				end if;
			end if;

			if do_write = '1' then
				memory(write_pointer) <= din;
			end if;
			
			if do_read = '1' then
				dout <= memory(read_pointer);
			end if;

		end if;
	end process;

end Behavioral;