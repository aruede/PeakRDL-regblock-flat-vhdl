#ifndef {{ map_name|upper }}_REGS_H
#define {{ map_name|upper }}_REGS_H

#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

/* Register Byte Offsets */
{%- for reg in registers %}
#define {{ map_name|upper }}_{{ reg.name|upper }}_OFFSET (0x{{ "%04X"|format(reg.offset) }}U)
{%- endfor %}

/* Field Bitmasks and Shifts */


{%- for reg in registers %}
{%- for field in reg.fields %}
/* Field: {{ field.name }} [SW: {{ field.sw_access_str }}, HW: {{ field.hw_access_str }}] */
#define {{ map_name|upper }}_{{ reg.name|upper }}_{{ field.name|upper }}_SHIFT ({{ field.lsb }}U)
#define {{ map_name|upper }}_{{ reg.name|upper }}_{{ field.name|upper }}_MASK (0x{{ "%X"|format(((2**field.width) - 1) * (2**field.lsb)) }}U)
{% endfor %}
{%- endfor %}

/* Memory-Mapped Register Layout Struct */
typedef struct {
{%- for reg in registers %}
    volatile uint32_t {{ reg.name|lower }}; /* Offset: 0x{{ "%04X"|format(reg.offset) }} */
{%- endfor %}
} {{ map_name|lower }}_regs_t;

#ifdef __cplusplus
}
#endif

#endif /* {{ map_name|upper }}_REGS_H */
