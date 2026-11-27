-- ============================================================================
-- tb_soda_invalid.vhd - invalid state code test of assignment 1 (2026-2027)
--                       VHDL-2008 (external names, force / release)
--
-- What does your FSM do if its state register holds the UNUSED code
-- (noise, radiation / single event upset, timing violation)?
--   Gray encoding: S0 = 00, S5 = 01, S10 = 11  -> invalid code 10
--
-- For every coin value (none, 5c, 10c, 20c) the testbench forces the invalid
-- code on the signal "state" of each design for one clock cycle (so both
-- designs must call their state register "state"), then releases it and
-- checks the requirements of the assignment:
--   R1  while the code is invalid: DISPENSE = RET5 = RET10 = 0
--   R2  after one rising clock edge the state is a valid code
--   R3  after that the machine works normally again (a few coins, checked
--       against the reference model, starting from the state it returned to)
-- It prints what each design does and ends with PASS or FAIL.
-- A design whose invalid code is a don't care ('-') shows '-' in RTL
-- simulation: the real behaviour depends on the K-map grouping / synthesis.
-- If a design is not written yet, set its TEST_ constant below to false.
--
-- Run with GHDL (the MinRV32 scripts use --std=08):
--   ./scripts/run_unit_tb.sh soda_invalid
--   ./scripts/run_unit_tb.sh --fst soda_invalid
--   ./scripts/view_wave.sh build/waves/tb_soda_invalid.fst
-- In Vivado use tb_soda.vhd and the GUI instead (Force Constant on the
-- signal state of a design, see the tools guide).
-- ============================================================================
library ieee;
use ieee.std_logic_1164.all;

entity tb_soda_invalid is
end entity tb_soda_invalid;

architecture sim of tb_soda_invalid is

  -- Which designs to test (false = not written yet)
  constant TEST_SODA_FSM  : boolean := true;
  constant TEST_SODA_KMAP : boolean := true;

  constant TCLK  : time    := 10 ns;
  constant PRICE : integer := 15;

  subtype code_t is std_logic_vector(1 downto 0);
  constant CODE_S0  : code_t := "00";
  constant CODE_S5  : code_t := "01";
  constant CODE_S10 : code_t := "11";
  constant CODE_BAD : code_t := "10";            -- the unused code of the Gray encoding

  type bool_arr is array (0 to 1) of boolean;
  type code_arr is array (0 to 1) of code_t;
  type int_arr  is array (0 to 1) of integer;
  constant TEST : bool_arr := (TEST_SODA_FSM, TEST_SODA_KMAP);

  function dut_name (i : natural) return string is
  begin
    if i = 0 then
      return "soda_fsm ";
    end if;
    return "soda_kmap";
  end function;

  component soda_fsm is
    port (CLK, RST : in std_logic; COIN : in std_logic_vector(1 downto 0);
          DISPENSE, RET5, RET10 : out std_logic);
  end component;
  component soda_kmap is
    port (CLK, RST : in std_logic; COIN : in std_logic_vector(1 downto 0);
          DISPENSE, RET5, RET10 : out std_logic);
  end component;

  signal CLK  : std_logic := '0';
  signal RST  : std_logic := '1';
  signal COIN : std_logic_vector(1 downto 0) := "00";
  signal done : boolean := false;
  signal inj  : boolean := false;                -- true: force the invalid code

  -- Outputs (DISPENSE & RET5 & RET10) and copies of the state registers
  signal out_fsm, out_kmap : std_logic_vector(2 downto 0) := "000";
  signal st_fsm,  st_kmap  : code_t := "00";

begin

  CLK <= not CLK after TCLK / 2 when not done else '0';

  g_fsm : if TEST_SODA_FSM generate
    u_fsm : soda_fsm
      port map (CLK => CLK, RST => RST, COIN => COIN, DISPENSE => out_fsm(2),
                RET5 => out_fsm(1), RET10 => out_fsm(0));
    st_fsm <= << signal .tb_soda_invalid.g_fsm.u_fsm.state : code_t >>;
    inject : process
      alias st is << signal .tb_soda_invalid.g_fsm.u_fsm.state : code_t >>;
    begin
      wait until inj;
      st <= force CODE_BAD;
      wait until not inj;
      st <= release;
    end process inject;
  end generate g_fsm;

  g_kmap : if TEST_SODA_KMAP generate
    u_kmap : soda_kmap
      port map (CLK => CLK, RST => RST, COIN => COIN, DISPENSE => out_kmap(2),
                RET5 => out_kmap(1), RET10 => out_kmap(0));
    st_kmap <= << signal .tb_soda_invalid.g_kmap.u_kmap.state : code_t >>;
    inject : process
      alias st is << signal .tb_soda_invalid.g_kmap.u_kmap.state : code_t >>;
    begin
      wait until inj;
      st <= force CODE_BAD;
      wait until not inj;
      st <= release;
    end process inject;
  end generate g_kmap;

  stim : process
    variable errors : natural := 0;
    variable cr     : int_arr;                     -- model credit of each design
    variable ok     : bool_arr;                    -- design is in a valid state
    variable st     : code_arr;

    type cents_arr is array (0 to 3) of integer;
    constant COINS : cents_arr := (0, 5, 10, 20);

    impure function got (i : natural) return std_logic_vector is
    begin
      if i = 0 then
        return out_fsm;
      end if;
      return out_kmap;
    end function;

    impure function state_of (i : natural) return code_t is
    begin
      if i = 0 then
        return st_fsm;
      end if;
      return st_kmap;
    end function;

    function code_of (cents : integer) return std_logic_vector is
    begin
      case cents is
        when 5      => return "01";
        when 10     => return "10";
        when 20     => return "11";
        when others => return "00";
      end case;
    end function;

    function name_of (c : code_t) return string is
    begin
      if c = CODE_S0 then
        return "S0 (" & to_string(c) & ")";
      elsif c = CODE_S5 then
        return "S5 (" & to_string(c) & ")";
      elsif c = CODE_S10 then
        return "S10 (" & to_string(c) & ")";
      end if;
      return "INVALID (" & to_string(c) & ")";
    end function;

    function credit_of (c : code_t) return integer is
    begin
      if c = CODE_S5 then
        return 5;
      elsif c = CODE_S10 then
        return 10;
      end if;
      return 0;
    end function;

    function is_valid (c : code_t) return boolean is
    begin
      return c = CODE_S0 or c = CODE_S5 or c = CODE_S10;
    end function;

    function expect (credit, cents : integer) return std_logic_vector is
    begin
      if cents = 0 or credit + cents < PRICE then
        return "000";
      end if;
      case credit + cents - PRICE is
        when 0      => return "100";
        when 5      => return "110";
        when 10     => return "101";
        when others => return "111";
      end case;
    end function;

    function next_credit (credit, cents : integer) return integer is
    begin
      if credit + cents >= PRICE then
        return 0;
      end if;
      return credit + cents;
    end function;

    procedure fail (msg : string) is
    begin
      errors := errors + 1;
      report msg severity warning;
    end procedure;

    -- R3: a few coins from the state each design returned to
    procedure resume is
      constant SEQ : cents_arr := (5, 10, 20, 0);
    begin
      for k in SEQ'range loop
        wait until falling_edge(CLK);
        COIN <= code_of(SEQ(k));
        wait for TCLK / 2 - 1 ns;
        for i in 0 to 1 loop
          if TEST(i) and ok(i) then
            if got(i) /= expect(cr(i), SEQ(k)) then
              fail("  R3 " & dut_name(i) & ": wrong outputs after recovery: "
                   & to_string(got(i)) & ", expected " & to_string(expect(cr(i), SEQ(k))));
            end if;
            cr(i) := next_credit(cr(i), SEQ(k));
          end if;
        end loop;
      end loop;
    end procedure;

  begin
    report "Gray encoding: S0=" & to_string(CODE_S0) & " S5=" & to_string(CODE_S5)
         & " S10=" & to_string(CODE_S10) & ", invalid code " & to_string(CODE_BAD);

    for k in COINS'range loop
      -- reset, then 5c so that the register does not already hold S0
      RST <= '1';
      wait for 2 * TCLK;
      wait until falling_edge(CLK);
      RST <= '0';
      COIN <= "01";
      wait until falling_edge(CLK);

      -- one cycle with the invalid code and the coin COINS(k)
      COIN <= code_of(COINS(k));
      inj  <= true;
      wait for TCLK / 2 - 1 ns;
      report "Invalid code " & to_string(CODE_BAD) & " + coin " & integer'image(COINS(k)) & "c:";
      for i in 0 to 1 loop
        if TEST(i) then
          report "  " & dut_name(i) & ": DISPENSE RET5 RET10 = " & to_string(got(i));
          if got(i) /= "000" then
            fail("  R1 " & dut_name(i) & ": outputs must be 000 in the invalid code");
          end if;
        end if;
      end loop;

      wait until rising_edge(CLK);
      wait for 1 ns;
      inj <= false;                                -- release: the FSM runs on its own
      wait for 1 ns;
      for i in 0 to 1 loop
        st(i) := state_of(i);
        ok(i) := is_valid(st(i));
        cr(i) := credit_of(st(i));
        if TEST(i) then
          report "  " & dut_name(i) & ": next state " & name_of(st(i));
          if not ok(i) then
            fail("  R2 " & dut_name(i) & ": still not in a valid state after one clock edge");
          end if;
        end if;
      end loop;
      if TEST_SODA_FSM and TEST_SODA_KMAP and st(0) /= st(1) then
        report "  note: soda_fsm and soda_kmap returned to different states";
      end if;

      resume;
    end loop;

    wait until falling_edge(CLK);
    COIN <= "00";
    if errors = 0 then
      report "tb_soda_invalid: PASS (R1, R2, R3 hold for every coin)";
    else
      report "tb_soda_invalid: FAIL (" & integer'image(errors) & " violations)" severity failure;
    end if;
    done <= true;
    wait;
  end process stim;

end architecture sim;
