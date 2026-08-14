from systemrdl.node import AddrmapNode, RegNode, FieldNode

class FieldData:
    def __init__(self, node: FieldNode):
        self.name = node.inst_name
        self.msb = node.high
        self.lsb = node.low
        self.width = node.width
        self.reset_val = node.get_property("reset") or 0

class RegisterData:
    def __init__(self, node: RegNode):
        self.name = node.inst_name
        self.offset = node.address_offset
        self.offset_hex = f"X\"{node.address_offset:04X}\""
        self.size = node.size
        self.fields = [FieldData(f) for f in node.fields()]

def extract_register_map(top_node: AddrmapNode) -> dict:
    registers = []
    for child in top_node.children():
        if isinstance(child, RegNode):
            registers.append(RegisterData(child))
            
    return {
        "map_name": top_node.inst_name,
        "addr_width": top_node.size.bit_length() if hasattr(top_node, 'size') else 16,
        "registers": registers,
    }