from vunit import VUnit
from pathlib import Path
import os

ROOT = Path(os.path.abspath(__file__)).parent.parent
SRC_PATH = ROOT / "test/"

print("File:", __file__)
print("Pathlib:", ROOT, SRC_PATH)

vu = VUnit.from_argv(compile_builtins=False)
vu.add_vhdl_builtins()
vu.add_verification_components()

# Create library 'lib'
lib = vu.add_library("lib")
lib.add_source_files([
    SRC_PATH / "olo/*.vhd",
    SRC_PATH / "./*.vhd"])

vu.add_compile_option('ghdl.a_flags',
    ['-frelaxed-rules', '-Wno-hide', '-Wno-shared']
)

vu.set_sim_option(
        "ghdl.elab_flags", 
        ['-frelaxed-rules']
)
vu.set_sim_option(
    "ghdl.sim_flags",
    ["--vcd=wave.vcd"]
)

tb = lib.test_bench("tb_simple")
tb = lib.test_bench("tb_all")

# Run vunit function
vu.main()
