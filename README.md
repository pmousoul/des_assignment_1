# Εργασία 1 (2026-2027): FSM Mealy για αυτόματο πωλητή αναψυκτικών

Ψηφιακά Ηλεκτρονικά Συστήματα (NNA-07-08), Τμήμα Πληροφορικής ΑΠΘ.

- **Εκφώνηση:** [`docs/assignment_1_2026-2027.docx`](docs/assignment_1_2026-2027.docx)
- **Οδηγός εργαλείων** (εικονική μηχανή, GHDL/GTKWave/Yosys, VS Code, Vivado βήμα προς βήμα):
  [`docs/tools_guide_minrv32_vivado.docx`](docs/tools_guide_minrv32_vivado.docx)

Τιμή 15 λεπτά, κέρματα 5/10/20 λεπτών. `COIN`: `00` κανένα κέρμα (η κατάσταση
διατηρείται), `01` 5c, `10` 10c, `11` 20c. Έξοδοι `DISPENSE`, `RET5`, `RET10`.
Καταστάσεις = η πίστωση, σε κώδικα Gray: S0 = `00` (αρχική), S5 = `01`, S10 = `11`·
ο κωδικός `10` είναι άκυρος. Η FSM υλοποιείται με δύο τρόπους: με την τυπική
περιγραφή FSM της VHDL (`soda_fsm`) και με τις εξισώσεις Karnaugh (`soda_kmap`).

## Τι περιέχει

| Φάκελος / αρχείο | Περιεχόμενο | Τι κάνετε |
|---|---|---|
| `docs/` | εκφώνηση και οδηγός εργαλείων | διαβάζετε |
| `rtl/soda_fsm.vhd` | σκελετός: τυπική περιγραφή FSM, κωδικοποίηση με σταθερές | συμπληρώνετε τα TODO |
| `rtl/soda_kmap.vhd` | σκελετός: οι εξισώσεις των πινάκων Karnaugh | γράφετε τις εξισώσεις |
| `sim/unit/tb_soda.vhd` | self-checking testbench και των δύο υλοποιήσεων | το τρέχετε |
| `sim/unit/tb_soda_invalid.vhd` | ο άκυρος κωδικός στον καταχωρητή `state` (VHDL-2008, GHDL) | το τρέχετε |
| `scripts/` | scripts του [MinRV32](https://github.com/gkeramidasCSD-Group/MinRV32) (Apache-2.0, `scripts/LICENSE-MinRV32`) | τα τρέχετε |

## Εντολές (από τον φάκελο `des_assignment_1`)

```sh
./scripts/run_unit_tb.sh soda              # tb_soda: PASS (4034 checks)
./scripts/run_unit_tb.sh soda_invalid      # tb_soda_invalid: PASS
./scripts/run_unit_tests.sh                # και τα δύο
./scripts/run_unit_tb.sh --fst soda && ./scripts/view_wave.sh build/waves/tb_soda.fst
./scripts/gen_schematic.sh soda_fsm        # σχηματικό Yosys (build/schematics/)
```

Με τους σκελετούς το `tb_soda` σταματά στο πρώτο λάθος: είναι αναμενόμενο. Όσο μια
υλοποίηση δεν είναι γραμμένη, βάλτε `false` στη σταθερά της (`TEST_SODA_FSM` ή
`TEST_SODA_KMAP`) στην αρχή και των δύο testbenches.

Μην αλλάξετε τα ονόματα των entities, των θυρών και του σήματος `state`
(`std_logic_vector(1 downto 0)`): τα χρησιμοποιούν τα testbenches.
Το project του Vivado φτιάξτε το στον φάκελο `vivado_project/` (αγνοείται από το git).
