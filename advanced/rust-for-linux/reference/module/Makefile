LLVM ?= -19
all clean:
	@test -f "$(KDIR)/Module.symvers"
	$(MAKE) -C "$(KDIR)" M="$(CURDIR)" ARCH=x86 LLVM="$(LLVM)" $(if $(filter clean,$@),clean,modules)
.PHONY: all clean
