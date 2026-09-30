import os
from datetime import datetime

from jinja2 import Environment, FileSystemLoader
from peakrdl.plugins.exporter import ExporterSubcommandPlugin

from .node_walker import extract_register_map


class FlatVhdlExporter(ExporterSubcommandPlugin):
    short_desc = "Generate register file VHDL and C headers from SystemRDL"

    def add_exporter_arguments(self, parser):
        parser.add_argument("--header-out", help="Output C header file path")
        parser.add_argument("--vhdl-out", help="Output VHDL file path")
        parser.add_argument("--md-out", help="Output Markdown documentation file path")
        parser.add_argument(
            "--copyright-holder",
            default="Contributors",
            help="Copyright holder to write into generated file headers (default: Contributors)",
        )
        parser.add_argument(
            "--copyright-year",
            default=str(datetime.now().year),
            help="Copyright year to include in generated file headers",
        )

    def do_export(self, top_node, options):
        data = extract_register_map(top_node)
        data["copyright_holder"] = options.copyright_holder or "Contributors"
        data["copyright_year"] = options.copyright_year or str(datetime.now().year)
        data["copyright"] = (
            f"-- Copyright (C) {data['copyright_year']} {data['copyright_holder']}"
        )

        template_dir = os.path.join(os.path.dirname(__file__), "templates")
        env = Environment(loader=FileSystemLoader(template_dir))

        # 1. Generate C Header if requested
        if options.header_out:
            c_template = env.get_template("c_header.h.j2")
            os.makedirs(os.path.dirname(os.path.abspath(options.header_out)), exist_ok=True)
            with open(options.header_out, "w") as f:
                f.write(c_template.render(data))
            print(f"Successfully generated C header: {options.header_out}")

        # 2. Generate VHDL if requested (or fallback to PeakRDL's -o output)
        vhdl_path = options.vhdl_out if options.vhdl_out else options.output
        if vhdl_path:
            vhdl_template = env.get_template("olo_vhdl.vhd.j2")
            os.makedirs(os.path.dirname(os.path.abspath(vhdl_path)), exist_ok=True)
            # Generate VHDL module
            with open(vhdl_path, "w") as f:
                f.write(vhdl_template.render(data))
            print(f"Successfully generated VHDL block: {vhdl_path}")
            # Generate VHDL package
            vhdl_package_template = env.get_template("vhdl_package.vhd.j2")
            package_path = os.path.splitext(vhdl_path)[0] + "_pkg.vhd"
            with open(package_path, "w") as f:
                f.write(vhdl_package_template.render(data))
            print(f"Successfully generated VHDL package: {package_path}")

        # 3. Generate Markdown Documentation if requested
        if options.md_out:
            md_template = env.get_template("doc.md.j2")
            os.makedirs(os.path.dirname(os.path.abspath(options.md_out)), exist_ok=True)
            with open(options.md_out, "w") as f:
                f.write(md_template.render(data))
            print(f"Successfully generated Markdown doc: {options.md_out}")