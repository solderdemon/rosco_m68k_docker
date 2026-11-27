IMAGE ?= rosco-m68k-toolchain:local
PLATFORM ?=

.PHONY: image shell smoke

image:
	docker build $(if $(PLATFORM),--platform "$(PLATFORM)") --tag "$(IMAGE)" .

shell: image
	docker run --rm --interactive --tty \
		--env HOME=/tmp \
		--user "$$(id -u):$$(id -g)" \
		--volume "$(CURDIR):/workspace" \
		--workdir /workspace \
		"$(IMAGE)"

smoke: image
	docker run --rm --interactive \
		--env HOME=/tmp \
		--user "$$(id -u):$$(id -g)" \
		"$(IMAGE)" sh < test/smoke.sh
