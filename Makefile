IMAGE ?= rosco-m68k-toolchain:local
PLATFORM ?= linux/amd64

.PHONY: image shell smoke

image:
	docker build --platform "$(PLATFORM)" --tag "$(IMAGE)" .

shell: image
	docker run --rm --interactive --tty \
		--env HOME=/tmp \
		--user "$$(id -u):$$(id -g)" \
		--volume "$(CURDIR):/workspace" \
		--workdir /workspace \
		"$(IMAGE)"

smoke: image
	docker run --rm "$(IMAGE)" sh -c \
		'command -v m68k-elf-gcc && command -v m68k-elf-ld && \
		 command -v m68k-elf-rosco-gcc && command -v m68k-elf-rosco-ld && \
		 command -v vasmm68k_mot && command -v srec_cat && command -v xosera-copasm'
