
NUM_TESTS:= 10000

.PHONY: clean check
a.out: a.o
	$(LD) -o $@ $^
a.o: calc.S
	$(CC) -xassembler-with-cpp -c -o $@ $<
clean:
	$(RM) a.out a.o
check: a.out
	@r=0; for i in {1..$(NUM_TESTS)}; do \
		printf -v hex "%04X%04X%04X%04X%04X%04X%04X%04X%04X%04X%04X%04X%04X%04X%04X%04X" \
			$$RANDOM $$RANDOM $$RANDOM $$RANDOM \
			$$RANDOM $$RANDOM $$RANDOM $$RANDOM \
			$$RANDOM $$RANDOM $$RANDOM $$RANDOM \
			$$RANDOM $$RANDOM $$RANDOM $$RANDOM; \
		r1=`echo "ibase=16;($${hex:0:32}+$${hex:32:32})%(2^80)" | bc`; \
		r2=`echo "ibase=16;$${hex:0:32};$${hex:32:32}" | bc | ./$< 2>/dev/null`; \
		if test $$r1 != $$r2; then \
			printf "Test failed: expected $$r1, got $$r2\n"; \
			r=1; \
		else printf 'Test passed: %8d of %-8d\r' $$i $(NUM_TESTS); \
		fi; done; exit $$r

