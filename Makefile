#https://makefiletutorial.com/
TARGET_EXECUTABLE := project

BUILD_DIR := Build

SRC_DIR := src
DEPS_DIR := # ./lib

REALCLEAN_DIR := $(BUILD_DIR)

BUNDLED_LIBRARIES := #print math

# LIBRARIES += $(BUNDLED_LIBRARIES:%=-l%)
BUILD_DIR := $(BUILD_DIR)/Release
ASM_FLAGS :=  -D F_CPU=16000000 

LIB_DIR := $(BUILD_DIR)/lib

ASM := avra 
AVRDUDE := avrdude
AVRDUDE_FLAGS := -F -V -c arduino -p ATMEGA328P -P /dev/ttyACM0 -b 115200 

SRCS := $(shell find $(SRC_DIR) -iname '*.asm')

BASENAME :=$(basename $(SRCS)) 
OBJS := $(BASENAME:%=$(BUILD_DIR)/%.obj)
HEX := $(BASENAME:%=$(BUILD_DIR)/%.hex)
EEPROM := $(BASENAME:%=$(BUILD_DIR)/%.eep.hex)

INC_DIR := $(shell find $(SRC_DIR) -type d)
INC_FLAGS := $(addprefix -I,$(INC_DIR))

# .PHONY all $(DEPS_DIR) 
# all: $(DEPS_DIR) $(BUILD_DIR)/$(TARGET_EXECUTABLE)

.PHONY: all 
all: $(HEX) $(EEPROM) 

$(BUILD_DIR)/%.hex: %.asm
	mkdir -p $(dir $@)
	$(ASM) $(ASM_FLAGS) $< -o $@ 

$(BUILD_DIR)/%.eep.hex: %.asm
	$(ASM) $(ASM_FLAGS) $< -e $@

.PHONY: push
push:
	$(info $(HEX))
	$(AVRDUDE) $(AVRDUDE_FLAGS) -U flash:w:$(HEX):i 

.PHONY: clear 
clear:
	$(ASM) $(ASM_FLAGS) util/clear.asm -o $(BUILD_DIR)/clear.hex
	$(AVRDUDE) $(AVRDUDE_FLAGS) -U flash:w:$(BUILD_DIR)/clear.hex:i
.PHONY: clean
clean:
	rm -vf $(HEX)
	rm -vf $(EEPROM)
#	$(MAKE) -C $(DEPS_DIR) clean

.PHONY: realclean
realclean:
	rm -rf $(REALCLEAN_DIR)
# $(MAKE) -C $(DEPS_DIR) realclean

