-- ============================================================================
-- soda_fsm.vhd - soda machine controller, Mealy FSM (assignment 1, 2026-2027)
-- Standard FSM description: state register + next-state/output process.
-- Gray encoding: S0 = 00, S5 = 01, S10 = 11; code 10 is invalid.
-- The state encoding is set ONLY by the constants S0, S5, S10 below.
--
-- Price 15c. COIN: 00 = no coin (keep the state), 01 = 5c, 10 = 10c, 11 = 20c.
-- The state is the credit collected so far: S0 = 0c (also the reset state),
-- S5 = 5c, S10 = 10c.
--
-- Student: <name>, <AEM>
--
-- TODO: complete the parts marked TODO. Keep the entity name, the port names
-- and the name of the state register signal ("state"): the testbenches use
-- them.
-- ============================================================================
library ieee;
use ieee.std_logic_1164.all;

entity soda_fsm is
  port (
    CLK      : in  std_logic;                     -- clock (rising edge)
    RST      : in  std_logic;                     -- asynchronous reset, active high -> S0
    COIN     : in  std_logic_vector(1 downto 0);  -- 00 none, 01 5c, 10 10c, 11 20c
    DISPENSE : out std_logic;                     -- give a soda
    RET5     : out std_logic;                     -- return a 5-cent coin
    RET10    : out std_logic                      -- return a 10-cent coin
  );
end entity soda_fsm;

architecture behavioral of soda_fsm is

  -- State encoding (Gray): the only place where the codes appear
  subtype state_t is std_logic_vector(1 downto 0);
  constant S0  : state_t := "00";
  constant S5  : state_t := "01";
  constant S10 : state_t := "11";

  -- Input encoding
  constant C5  : std_logic_vector(1 downto 0) := "01";
  constant C10 : std_logic_vector(1 downto 0) := "10";
  constant C20 : std_logic_vector(1 downto 0) := "11";

  -- Output encoding: DISPENSE & RET5 & RET10
  subtype out_t is std_logic_vector(2 downto 0);
  constant O_NONE : out_t := "000";
  -- TODO: constants for the other output combinations you need

  signal state, next_state : state_t;
  signal outs              : out_t;

  -- Keep the encoding above (no FSM extraction / re-encoding by Vivado)
  attribute fsm_encoding : string;
  attribute fsm_encoding of state : signal is "none";

begin

  -- State register with asynchronous reset
  state_reg : process (CLK, RST)
  begin
    if RST = '1' then
      state <= S0;
    elsif rising_edge(CLK) then
      state <= next_state;
    end if;
  end process state_reg;

  -- Next-state and output logic (Mealy: depends on state and COIN)
  comb : process (state, COIN)
  begin
    next_state <= state;                     -- default: no coin -> keep the state
    outs       <= O_NONE;                    -- default: no outputs
    case state is
      when S0 =>
        null;                                -- TODO: case COIN is ...
      when S5 =>
        null;                                -- TODO
      when S10 =>
        null;                                -- TODO
      when others =>                         -- the invalid code 10
        null;                                -- TODO: your solution for the invalid code
    end case;
  end process comb;

  DISPENSE <= outs(2);
  RET5     <= outs(1);
  RET10    <= outs(0);

end architecture behavioral;
