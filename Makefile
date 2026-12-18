ifdef VPM_TRIPLET
PREFIX := vpm/$(VPM_TRIPLET)
vpm : $(PREFIX)/lib/libdfile$(VPM_SHLIB_EXT) $(PREFIX)/include/dfile.h

$(PREFIX)/include/%.h : include/%.h
	@mkdir -p $(dir $@)
	cp $< $@
else
PREFIX := .
endif

OBJ := $(addprefix $(PREFIX)/build/, dfile.o dprintf.o dragonbox.o fast_float.o dsanity.o dscanf.o)
WIN_OBJ := $(OBJ:.o=.exe.o)
EM_OBJ := $(OBJ:.o=.em.o)

DEP := $(OBJ:.o=.d) $(WIN_OBJ:.o=.d) $(EM_OBJ:.o=.d)


all : $(PREFIX)/lib/libdfile.so $(PREFIX)/lib/libdfile.dll

.PHONY: clean all

CFLAGS += -Iinclude -g

$(PREFIX)/lib/libdfile.so : $(OBJ)
	@mkdir -p $(dir $@)
	gcc -shared -o $@ $^

$(PREFIX)/lib/libdfile.dll : $(WIN_OBJ)
	@mkdir -p $(dir $@)
	/usr/bin/x86_64-w64-mingw32-gcc -shared -o $@ $^ -lgcc_eh

# Remember: DFILE is LGPL, so if you statically link, your software has to be GPL or you have to linkable object files
$(PREFIX)/lib/libdfile.a : $(EM_OBJ)
	@mkdir -p $(dir $@)
	emar rcs $@ $^

$(PREFIX)/build/%.o : src/%.c
	@mkdir -p $(dir $@)
	gcc -c -o $@ $< -fPIC -MMD -MP $(CFLAGS)

$(PREFIX)/build/%.o : src/%.cpp
	@mkdir -p $(dir $@)
	gcc -c -o $@ $< -fPIC -MMD -MP -fvisibility=hidden -Os $(CFLAGS)

$(PREFIX)/build/%.em.o : src/%.c
	@mkdir -p $(dir $@)
	emcc -Wno-gnu -c -o $@ $< -MMD -MP $(CFLAGS)

$(PREFIX)/build/%.em.o : src/%.cpp
	@mkdir -p $(dir $@)
	emcc -c -o $@ $< -MMD -MP -Os $(CFLAGS)

$(PREFIX)/build/%.exe.o : src/%.c
	@mkdir -p $(dir $@)
	/usr/bin/x86_64-w64-mingw32-gcc -c -o $@ $< -MMD -MP $(CFLAGS)

$(PREFIX)/build/%.exe.o : src/%.cpp
	@mkdir -p $(dir $@)
	/usr/bin/x86_64-w64-mingw32-gcc -c -o $@ $< -fno-exceptions -MMD -MP -fvisibility=hidden -Os $(CFLAGS)

clean :
	-\rm -f $(OBJ) $(WIN_OBJ) $(EM_OBJ) dfile.dll libdfile.so libemdfile.a a.out a.exe $(DEP)

-include $(DEP)
