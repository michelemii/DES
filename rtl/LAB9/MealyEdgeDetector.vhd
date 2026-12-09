
library IEEE;
	use IEEE.STD_LOGIC_1164.ALL;

entity MealyEdgeDetector is
	Port (
		clk	: in std_logic;
		reset : in std_logic;
		signal_in : in std_logic;
		upEdge : out std_logic;
		downEdge : out std_logic
	);
end MealyEdgeDetector;

architecture Behavioral of MealyEdgeDetector is

	type state_t is (IDLE, WAITING_UP, WAITING_DOWN);
	signal state, nextState : state_t := IDLE;

begin

	nextStateLogic : process (state, signal_in)
	begin
		nextState <= state;

		case state is
			when IDLE =>
				if signal_in = '1' then
					nextState <= WAITING_UP;
				end if;

			when WAITING_UP =>			
				if signal_in = '0' then
					nextState <= WAITING_DOWN;
				end if;

			when WAITING_DOWN =>		
				if signal_in = '1' then
					nextState <= WAITING_UP;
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

	outputLogic : process (state, signal_in)
	begin
		upEdge <= '0';
		downEdge <= '0';

		case state is
			when IDLE | WAITING_DOWN =>
				if signal_in = '1' then
					upEdge <= '1';		
				end if;

			when WAITING_UP =>
				if signal_in = '0' then
					downEdge <= '1';
				end if;
		end case;
	end process;

end Behavioral;