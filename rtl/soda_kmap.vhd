-- ============================================================================
-- soda_kmap.vhd - soda machine controller, Mealy FSM (assignment 1, 2026-2027)
-- Dataflow description: the simplified equations of your Karnaugh maps for
-- the Gray encoding (S0 = 00, S5 = 01, S10 = 11; code 10 is invalid),
-- with your solution for the invalid code. Variables Q1 Q0 C1 C0.
--
-- Price 15c. COIN: 00 = no coin (keep the state), 01 = 5c, 10 = 10c, 11 = 20c.
--
-- Student: <name>, <AEM>
--
-- TODO: write the five equations below. Keep the entity name, the port names
-- and the name of the state register signal ("state"): the testbenches use
-- them.
-- ============================================================================
library ieee;
use ieee.std_logic_1164.all;

entity soda_kmap is
  port (
    CLK      : in  std_logic;                     -- clock (rising edge)
    RST      : in  std_logic;                     -- asynchronous reset, active high -> S0
    COIN     : in  std_logic_vector(1 downto 0);  -- 00 none, 01 5c, 10 10c, 11 20c
    DISPENSE : out std_logic;                     -- give a soda
    RET5     : out std_logic;                     -- return a 5-cent coin
    RET10    : out std_logic                      -- return a 10-cent coin
  );
end entity soda_kmap;

architecture dataflow of soda_kmap is

  -- State register: Q1 = state(1), Q0 = state(0)
  signal state          : std_logic_vector(1 downto 0);
  signal Q1, Q0, C1, C0 : std_logic;
  signal D1, D0         : std_logic;          -- next state

  attribute fsm_encoding : string;
  attribute fsm_encoding of state : signal is "none";

begin

  state_reg : process (CLK, RST)
  begin
    if RST = '1' then
      state <= "00";                            -- S0
    elsif rising_edge(CLK) then
      state <= D1 & D0;
    end if;
  end process state_reg;

  Q1 <= state(1);
  Q0 <= state(0);
  C1 <= COIN(1);
  C0 <= COIN(0);

  -- Next state (TODO: your K-map equations, e.g. D1 <= (Q1 and not C0) or ...)
  D1 <= '0';
  D0 <= '0';

  -- Outputs (Mealy) (TODO)
  DISPENSE <= '0';
  RET5     <= '0';
  RET10    <= '0';

end architecture dataflow;
