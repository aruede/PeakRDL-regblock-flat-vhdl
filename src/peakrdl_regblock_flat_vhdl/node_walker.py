from systemrdl.node import AddrmapNode, RegNode, FieldNode
from systemrdl.rdltypes import AccessType

class FieldData:
    def __init__(self, node: FieldNode):
        self.name = node.inst_name
        self.msb = node.high
        self.lsb = node.low
        self.width = node.width
        self.reset_val = node.get_property("reset") or 0
        self.desc = node.get_property("desc") or ""

        # self.shift = node.low
        # mask_val = ((1 << node.width) - 1) << node.low
        # self.mask = f"0x{mask_val:08X}U"


        # Determine SW capabilities
        sw_access = node.get_property("sw")
        self.sw_read = sw_access in (AccessType.r, AccessType.rw)
        self.sw_write = sw_access in (AccessType.w, AccessType.rw)
        self.sw_access_str = sw_access.name.upper() if sw_access else "RW"

        # Determine HW capabilities
        hw_access = node.get_property("hw")
        print(hw_access)
        self.hw_has_access = hw_access is not None and hw_access != AccessType.na
        self.hw_read = hw_access in (AccessType.r, AccessType.rw)
        self.hw_write = hw_access in (AccessType.w, AccessType.rw)
        self.hw_access_str = hw_access.name.upper() if hw_access else "R"


class RegisterData:
    def __init__(self, node: RegNode):
        self.name = node.inst_name
        self.offset = node.address_offset
        self.offset_hex = f"x\"{node.address_offset:08X}\""
        self.size = node.size
        self.fields = [FieldData(f) for f in node.fields()]
        self.desc = node.get_property("desc") or ""

def extract_register_map(top_node: AddrmapNode) -> dict:
    registers = []
    for child in top_node.children():
        if isinstance(child, RegNode):
            registers.append(RegisterData(child))

    if hasattr(top_node, 'size') and top_node.size > 0:
        addr_width = (top_node.size - 1).bit_length()
    else:
        addr_width = 16  # Fallback default

    return {
        "map_name": top_node.inst_name,
        "addr_width": addr_width,
        "registers": registers,
    }