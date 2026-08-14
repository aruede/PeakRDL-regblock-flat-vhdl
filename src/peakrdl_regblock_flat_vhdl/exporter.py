import os
from jinja2 import Environment, FileSystemLoader
from peakrdl.plugins.exporter import ExporterSubcommandPlugin
from .node_walker import extract_register_map

class FlatVhdlExporter(ExporterSubcommandPlugin):
    short_desc = "Generate simple C headers from SystemRDL"

    def add_exporter_arguments(self, parser):
        # PeakRDL already adds -o/--output automatically. 
        # Only add your custom flags here:
        parser.add_argument("--header-out", help="Output C header file path")

    def do_export(self, top_node, options):
        data = extract_register_map(top_node)

        # Setup Jinja Environment pointing to local templates folder
        template_dir = os.path.join(os.path.dirname(__file__), "templates")
        env = Environment(loader=FileSystemLoader(template_dir))

        # Use --header-out if specified, otherwise fall back to PeakRDL's native -o output
        header_path = options.header_out if options.header_out else options.output
        
        c_template = env.get_template("c_header.h")
        
        os.makedirs(os.path.dirname(os.path.abspath(header_path)), exist_ok=True)
        with open(header_path, "w") as f:
            f.write(c_template.render(data))
        print(f"Successfully generated C header: {header_path}")