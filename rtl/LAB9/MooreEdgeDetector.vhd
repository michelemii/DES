library IEEE;
	use IEEE.STD_LOGIC_1164.ALL;

entity EdgeDetector is
	Port (
		clk	: in std_logic;
		reset : in std_logic;
		signal_in : in std_logic;
		upEdge	: out std_logic;
		downEdge : out std_logic
	);
end EdgeDetector;

architecture Behavioral of EdgeDetector is

	type state_t is (IDLE, UP_DETECTED, WAITING_UP, DOWN_DETECTED, WAITING_DOWN);
	signal state, nextState : state_t := IDLE;

begin

	nextStateLogic : process (state, signal_in)
	begin
		nextState <= state;

		case state is
			when IDLE =>
				if signal_in = '1' then
					nextState <= UP_DETECTED;
				end if;

			when UP_DETECTED =>
				if signal_in = '1' then
					nextState <= WAITING_UP;
				else
					nextState <= DOWN_DETECTED;
				end if;

			when WAITING_UP =>
				if signal_in = '0' then
					nextState <= DOWN_DETECTED;
				end if;

			when DOWN_DETECTED =>
				if signal_in = '0' then
					nextState <= WAITING_DOWN;
				else
					nextState <= UP_DETECTED;
				end if;

			when WAITING_DOWN =>
				if signal_in = '1' then
					nextState <= UP_DETECTED;
				end if;
		end case;
	end process;

	synchronousLogic : process (reset, clk)
	begin
		if reset = '1' then
			state <= IDLE;
		elsif rising_edge(clk) then
			state <= nextState;
		end if;
	end process;

	outputLogic : process (state)
	begin
		upEdge <= '0';
		downEdge <= '0';

		case state is
			when UP_DETECTED => 
			     upEdge <= '1';
			when DOWN_DETECTED => 
			     downEdge <= '1';
			when others => 
			     null;
		end case;
	end process;

end Behavioral;