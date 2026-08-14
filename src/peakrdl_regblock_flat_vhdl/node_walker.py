from systemrdl.node import AddrmapNode, RegNode, FieldNode

class FieldData:
    def __init__(self, node: FieldNode):
        self.name = node.inst_name
        self.msb = node.high
        self.lsb = node.low
        self.width = node.width

class RegisterData:
    def __init__(self, node: RegNode):
        self.name = node.inst_name
        self.offset = node.address_offset
        self.size = node.size
        self.fields = [FieldData(f) for f in node.fields()]

def extract_register_map(top_node: AddrmapNode) -> dict:
    registers = []
    
    # Iterate through immediate children or use a simple recursive check
    for child in top_node.children():
        if isinstance(child, RegNode):
            registers.append(RegisterData(child))
            
    return {
        "map_name": top_node.inst_name,
        "registers": registers,
    }