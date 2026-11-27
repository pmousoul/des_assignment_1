-- ============================================================================
-- tb_soda.vhd - self-checking testbench of assignment 1 (2026-2027)
--
-- Soda machine, Mealy FSM. Price 15c.
--   COIN: 00 = no coin (the FSM keeps its state), 01 = 5c, 10 = 10c, 11 = 20c
--   outputs DISPENSE, RET5, RET10 (change 15c = RET5 + RET10)
--
-- Tests your two designs, rtl/soda_fsm.vhd (standard FSM description) and
-- rtl/soda_kmap.vhd (Karnaugh-map equations), with the same inputs and
-- compares their outputs, in every clock cycle, with a reference model
-- written here (the credit in cents). It uses only the ports.
--   1) a directed sequence that passes through every (state, coin) pair,
--      printed cycle by cycle,
--   2) an asynchronous reset in the middle of a clock cycle,
--   3) 2000 random cycles (coins and "no coin").
-- If a design is not written yet, set its TEST_ constant below to false.
--
-- Run (MinRV32 scripts, from the des_assignment_1 folder):
--   ./scripts/run_unit_tb.sh soda                  -> "tb_soda: PASS"
--   ./scripts/run_unit_tb.sh --fst soda            (+ build/waves/tb_soda.fst)
--   ./scripts/view_wave.sh build/waves/tb_soda.fst
-- or in Vivado: add as simulation source, Run Behavioral Simulation, Run All.
--
-- Waves: CREDIT and EXP_DISPENSE, EXP_RET5, EXP_RET10 are the reference model
-- (what every design must do); the designs are g_fsm/u_fsm, g_kmap/u_kmap.
-- Timing: COIN changes at the falling edge of CLK. The Mealy outputs of a
-- coin are checked in the SAME cycle, 1 ns before the rising edge; the new
-- state is stored at that rising edge.
-- VHDL-93 compatible (GHDL, Vivado XSim; checked with Vivado 2019.2 and 2024.2).
-- ============================================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.math_real.all;

entity tb_soda is
end entity tb_soda;

architecture sim of tb_soda is

  -- Which designs to test (false = not written yet)
  constant TEST_SODA_FSM  : boolean := true;
  constant TEST_SODA_KMAP : boolean := true;

  constant TCLK  : time    := 10 ns;              -- 100 MHz
  constant PRICE : integer := 15;

  -- Directed sequence: '0' = no coin, '1' = 5c, '2' = 10c, '4' = 20c.
  -- From S0 it passes through all 12 (state, coin) pairs.
  constant SEQ : string := "010101224121424";

  type bool_arr is array (0 to 1) of boolean;
  constant TEST : bool_arr := (TEST_SODA_FSM, TEST_SODA_KMAP);

  component soda_fsm is
    port (CLK, RST : in std_logic; COIN : in std_logic_vector(1 downto 0);
          DISPENSE, RET5, RET10 : out std_logic);
  end component;
  component soda_kmap is
    port (CLK, RST : in std_logic; COIN : in std_logic_vector(1 downto 0);
          DISPENSE, RET5, RET10 : out std_logic);
  end component;

  signal CLK    : std_logic := '0';
  signal RST    : std_logic := '1';
  signal COIN   : std_logic_vector(1 downto 0) := "00";
  signal done   : boolean := false;

  -- Reference model (for the waves): credit after the clock edge, and the
  -- outputs every design must give in the current cycle
  signal credit       : integer := 0;
  signal exp_out      : std_logic_vector(2 downto 0) := "000";   -- DISPENSE RET5 RET10
  signal EXP_DISPENSE : std_logic;
  signal EXP_RET5     : std_logic;
  signal EXP_RET10    : std_logic;

  -- Outputs of the designs: DISPENSE & RET5 & RET10
  signal out_fsm, out_kmap : std_logic_vector(2 downto 0) := "000";

  -- std_logic_vector -> string (VHDL-93 has no to_string)
  function img (v : std_logic_vector) return string is
    variable s : string(1 to v'length);
    variable k : integer := 1;
  begin
    for i in v'range loop
      case v(i) is
        when '0'    => s(k) := '0';
        when '1'    => s(k) := '1';
        when 'U'    => s(k) := 'U';
        when 'X'    => s(k) := 'X';
        when '-'    => s(k) := '-';
        when others => s(k) := '?';
      end case;
      k := k + 1;
    end loop;
    return s;
  end function;

  function dut_name (i : natural) return string is
  begin
    if i = 0 then
      return "soda_fsm";
    end if;
    return "soda_kmap";
  end function;

begin

  CLK <= not CLK after TCLK / 2 when not done else '0';

  EXP_DISPENSE <= exp_out(2);
  EXP_RET5     <= exp_out(1);
  EXP_RET10    <= exp_out(0);

  g_fsm : if TEST_SODA_FSM generate
    u_fsm : soda_fsm
      port map (CLK => CLK, RST => RST, COIN => COIN, DISPENSE => out_fsm(2),
                RET5 => out_fsm(1), RET10 => out_fsm(0));
  end generate g_fsm;

  g_kmap : if TEST_SODA_KMAP generate
    u_kmap : soda_kmap
      port map (CLK => CLK, RST => RST, COIN => COIN, DISPENSE => out_kmap(2),
                RET5 => out_kmap(1), RET10 => out_kmap(0));
  end generate g_kmap;

  stim : process
    variable cr      : integer := 0;              -- credit before the clock edge
    variable errors  : natural := 0;
    variable checks  : natural := 0;
    variable seed1   : positive := 7;
    variable seed2   : positive := 11;
    variable r       : real;

    impure function got (i : natural) return std_logic_vector is
    begin
      if i = 0 then
        return out_fsm;
      end if;
      return out_kmap;
    end function;

    -- Expected outputs (DISPENSE & RET5 & RET10) and next credit
    procedure model (cents : in integer; o : out std_logic_vector(2 downto 0);
                     nxt : out integer) is
      variable total : integer;
    begin
      total := cr + cents;
      if cents = 0 then
        o := "000"; nxt := cr;                    -- no coin: keep the state
      elsif total >= PRICE then
        case total - PRICE is                     -- change
          when 0      => o := "100";
          when 5      => o := "110";
          when 10     => o := "101";
          when others => o := "111";
        end case;
        nxt := 0;
      else
        o := "000"; nxt := total;
      end if;
    end procedure;

    -- Compare the outputs of every tested design with the expected ones
    procedure compare (exp : in std_logic_vector(2 downto 0); cents : in integer;
                       note : in string) is
    begin
      for i in 0 to 1 loop
        if TEST(i) then
          checks := checks + 1;
          if got(i) /= exp then
            errors := errors + 1;
            report dut_name(i) & note & ": credit " & integer'image(cr) & "c, coin "
                 & integer'image(cents) & "c -> DISPENSE RET5 RET10 = " & img(got(i))
                 & ", expected " & img(exp)
              severity error;
          end if;
        end if;
      end loop;
    end procedure;

    -- One clock cycle with the given coin (0 = no coin)
    procedure cycle (cents : in integer; show : in boolean) is
      variable exp : std_logic_vector(2 downto 0);
      variable nxt : integer;
    begin
      wait until falling_edge(CLK);
      case cents is
        when 5      => COIN <= "01";
        when 10     => COIN <= "10";
        when 20     => COIN <= "11";
        when others => COIN <= "00";
      end case;
      model(cents, exp, nxt);
      exp_out <= exp;                             -- for the waves
      wait for TCLK / 2 - 1 ns;                   -- 1 ns before the rising edge
      compare(exp, cents, "");
      if show then
        report "credit " & integer'image(cr) & "c + coin " & integer'image(cents)
             & "c -> DISPENSE RET5 RET10 = " & img(exp) & ", next credit "
             & integer'image(nxt) & "c";
      end if;
      cr := nxt;
      wait until rising_edge(CLK);
      credit <= cr;
    end procedure;

  begin
    -- Reset for two clock periods
    RST <= '1';
    wait for 2 * TCLK;
    wait until falling_edge(CLK);
    RST <= '0';
    cr := 0;
    credit <= 0;

    -- 1) Directed sequence
    report "Directed sequence (every state and coin):";
    for k in SEQ'range loop
      case SEQ(k) is
        when '1'    => cycle(5, true);
        when '2'    => cycle(10, true);
        when '4'    => cycle(20, true);
        when others => cycle(0, true);
      end case;
    end loop;

    -- 2) Asynchronous reset in the middle of a cycle, with credit 10c
    cycle(10, false);
    wait until falling_edge(CLK);
    COIN <= "00";
    exp_out <= "000";
    wait for 2 ns;
    RST <= '1';                                   -- no clock edge needed
    wait for 1 ns;
    cr := 0;
    credit <= 0;
    COIN <= "11";                                 -- 20c with S0: soda + 5c
    exp_out <= "110";
    wait for 1 ns;
    compare("110", 20, " (after the asynchronous reset)");
    wait until rising_edge(CLK);                  -- RST still 1: stays in S0
    wait until falling_edge(CLK);
    COIN <= "00";
    exp_out <= "000";
    RST <= '0';

    -- 3) Random coins, about one cycle in four without a coin
    for k in 1 to 2000 loop
      uniform(seed1, seed2, r);
      if r < 0.25 then
        cycle(0, false);
      elsif r < 0.50 then
        cycle(5, false);
      elsif r < 0.75 then
        cycle(10, false);
      else
        cycle(20, false);
      end if;
    end loop;

    wait until falling_edge(CLK);
    COIN <= "00";
    exp_out <= "000";
    if errors = 0 then
      report "tb_soda: PASS (" & integer'image(checks) & " checks)";
    else
      report "tb_soda: FAIL (" & integer'image(errors) & " errors in "
           & integer'image(checks) & " checks)" severity failure;
    end if;
    done <= true;
    wait;
  end process stim;

end architecture sim;
