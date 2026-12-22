# Whole-program extraction of the compiler with Custard.
#
# See doc/ref/custard.md, section 12.10.  Custard is whole-program: it reads
# the checked files of the entire program at once and writes one source
# file per F* module plus a .cui describing the unit. A single rule depends
# on every checked file.
#
# Dune keys recompilation on file contents. For Cherry, keep unchanged files
# and their timestamps so Make can reuse the objects compiled from them.
#
# The caller sets:
#   CUSTARD_UNIT   -- the name of the link unit (also the .cui's name)
#   CUSTARD_ROOT   -- the F* file(s) holding the entry points
#   CUSTARD_ENTRIES -- --custard_entry / --custard_entrypoints flags
# and optionally:
#   CUSTARD_LINK     -- .cui files of the units this one is loaded into,
#                       in dependency order (section 13)
#   CUSTARD_DEPS     -- extra files the extraction depends on
#   CUSTARD_CODEGEN  -- backend selection and extra codegen flags
#   CUSTARD_INIT_GLOBALS -- --custard_init_globals, or empty for a stage0
#                       that does not know the option

CUSTARD_FLAGS += --lax
CUSTARD_CODEGEN ?= --codegen OCaml
CUSTARD_FLAGS += $(CUSTARD_CODEGEN)
CUSTARD_FLAGS += --custard_split
CUSTARD_FLAGS += --custard_unit $(CUSTARD_UNIT)
# Always emit the unit's <unit>_init_globals and declare it in its header, so
# that a C/Cherry unit embedded in another program (the compiler's plugins,
# Pulse linked into the compiler) can be initialized without knowing whether
# it has globals to set up (doc/ref/custard.md, --custard_init_globals).  The
# OCaml backend ignores it.
CUSTARD_INIT_GLOBALS ?= --custard_init_globals
CUSTARD_FLAGS += $(CUSTARD_INIT_GLOBALS)
CUSTARD_FLAGS += $(CUSTARD_ENTRIES)
CUSTARD_FLAGS += $(patsubst %,--custard_link %,$(CUSTARD_LINK))
# -321 unused warning about interface-less modules, -274 deprecation,
# -272 top-level effect, -241 stale dependencies: all four are about the
# corpus rather than about the extraction.
CUSTARD_FLAGS += --warn_error -321-274-272-241

CUSTARD_STAMP := $(OUTPUT_DIR)/.custard.touch

$(CUSTARD_STAMP): $(ALL_CHECKED_FILES) $(CUSTARD_LINK) $(CUSTARD_DEPS)
	$(call msg, "CUSTARD", $(CUSTARD_UNIT))
ifneq ($(filter Cherry,$(CUSTARD_CODEGEN)),)
	@set -eu; \
	out="$(OUTPUT_DIR)"; out=$${out%/}; \
	mkdir -p "$$out"; \
	tmp=$$(mktemp -d "$$out.tmp.XXXXXXXX"); \
	trap 'rm -f "$$tmp"/*; rmdir "$$tmp"' EXIT; \
	$(FSTAR) --odir "$$tmp" --already_cached ',*' $(CUSTARD_FLAGS) $(CUSTARD_ROOT); \
	if [ ! -f "$$tmp/$(CUSTARD_UNIT).cui" ]; then \
	  echo "Custard did not produce $(CUSTARD_UNIT).cui" >&2; exit 1; \
	fi; \
	for old in "$$out"/*.c "$$out"/*.h "$$out"/*.cui; do \
	  [ -f "$$old" ] || continue; \
	  [ -f "$$tmp/$${old##*/}" ] && continue; \
	  rm -f "$$old"; \
	  case "$$old" in *.c) rm -f "$${old%.c}.o";; esac; \
	done; \
	for file in "$$tmp"/*; do \
	  dest="$$out/$${file##*/}"; \
	  if [ ! -f "$$dest" ]; then \
	    mv -f "$$file" "$$dest"; \
	  else \
	    cmp "$$file" "$$dest" >/dev/null || { \
	      status=$$?; \
	      [ "$$status" -eq 1 ] || exit "$$status"; \
	      mv -f "$$file" "$$dest"; \
	    }; \
	  fi; \
	done
else
	rm -rf $(OUTPUT_DIR)
	mkdir -p $(OUTPUT_DIR)
	$(FSTAR) --already_cached ',*' $(CUSTARD_FLAGS) $(CUSTARD_ROOT)
endif
	touch $@
	$(maybe_touch)

.PHONY: custard
custard: $(CUSTARD_STAMP)
