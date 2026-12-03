# Makefile -- run the code of "Essentials of Programming Languages", 2nd edition.
#
#   make image      build the image (Fedora + every Scheme system Fedora packages)
#   make test       run all of the book's code under Chez Scheme and under Gambit
#   make test-upstream   the same for the authors' files as imported (upstream/)
#   make scheme     a Chez Scheme prompt with the book's infrastructure loaded
#   make gambit     the same with Gambit Scheme
#   make shell      a bash prompt in the container, repository mounted

.DEFAULT_GOAL := help

CONTAINER_CMD ?= $(shell command -v podman >/dev/null 2>&1 && echo podman || echo docker)
CONTAINER_NAME = essentialsofprogramminglanguages2ndedition

# Extra flags for every container `run`. Auto-set when running nested inside a
# runClaudeInContainer/runCrushInContainer sandbox (which exports NESTED_PODMAN=1,
# making --cgroups=disabled apply so podman-in-podman works); empty, and
# byte-identical behavior, on a normal host. Overridable:
#   make test PODMAN_RUN_FLAGS='--cgroups=disabled --network=none'
# On `run` lines only, never `build` (podman build rejects --cgroups).
PODMAN_RUN_FLAGS ?= $(if $(filter 1,$(NESTED_PODMAN)),--cgroups=disabled)

# In-container path of the repository.
REPO_MOUNT = /$(CONTAINER_NAME)

# The repository and the launcher script, mounted into every run. :Z relabels
# for SELinux.
FILES_TO_MOUNT = \
	-v "$(shell pwd)":$(REPO_MOUNT):Z \
	-v ./entrypoint/shell.sh:/usr/local/bin/shell.sh:Z

# One container invocation for every target, so they cannot drift apart.
RUN_FLAGS = --entrypoint /bin/bash $(FILES_TO_MOUNT)

.PHONY: all
all: image test ## Build the image and run the tests

.PHONY: image
image: ## Build the image
	$(CONTAINER_CMD) build -t $(CONTAINER_NAME) -f Dockerfile .

.PHONY: shell
shell: image ## Interactive bash in the container (repository at /$(CONTAINER_NAME))
	$(CONTAINER_CMD) run $(PODMAN_RUN_FLAGS) --rm -it $(RUN_FLAGS) $(CONTAINER_NAME) /usr/local/bin/shell.sh

.PHONY: shell-exec
# First line of a target that runs in the image and must not build it: say what to run
# when the image is absent.
REQUIRE_IMAGE = @$(CONTAINER_CMD) image exists $(CONTAINER_NAME) || \
	{ echo "no '$(CONTAINER_NAME)' image: run 'make image' first"; exit 2; }

shell-exec: ## Run a script or command in the container (no TTY): make shell-exec SCRIPT=path | CMD='...'
	$(if $(strip $(SCRIPT)$(CMD)),,$(error usage: make shell-exec SCRIPT=<repo-relative path> | CMD="..."))
	$(REQUIRE_IMAGE)
	$(CONTAINER_CMD) run $(PODMAN_RUN_FLAGS) --rm $(RUN_FLAGS) $(CONTAINER_NAME) /usr/local/bin/shell.sh \
		-c '$(if $(CMD),$(CMD),exec bash $(SCRIPT))'

.PHONY: scheme
scheme: image ## Chez Scheme prompt with the book's infrastructure loaded; try (load "3-5.scm") (run-all)
	$(CONTAINER_CMD) run $(PODMAN_RUN_FLAGS) --rm -it $(RUN_FLAGS) $(CONTAINER_NAME) /usr/local/bin/shell.sh \
		-c 'exec scheme chez/init.scm'

.PHONY: gambit
gambit: image ## Gambit Scheme prompt with the book's infrastructure loaded; try (load "3-5.scm") (run-all)
	$(CONTAINER_CMD) run $(PODMAN_RUN_FLAGS) --rm -it $(RUN_FLAGS) $(CONTAINER_NAME) /usr/local/bin/shell.sh \
		-c 'exec gsi gambit/init.scm -'

.PHONY: test
test: test-chez test-gambit ## Run all of the book's code under Chez Scheme and under Gambit; fails if any test fails

.PHONY: test-chez
test-chez: image ## Run every group of the book's code under Chez Scheme
	$(CONTAINER_CMD) run $(PODMAN_RUN_FLAGS) --rm $(RUN_FLAGS) $(CONTAINER_NAME) /usr/local/bin/shell.sh \
		-c 'exec bash entrypoint/test.sh chez'

.PHONY: test-gambit
test-gambit: image ## Run every group of the book's code under Gambit Scheme
	$(CONTAINER_CMD) run $(PODMAN_RUN_FLAGS) --rm $(RUN_FLAGS) $(CONTAINER_NAME) /usr/local/bin/shell.sh \
		-c 'exec bash entrypoint/test.sh gambit'

.PHONY: test-upstream
test-upstream: image ## Run the same gate on the authors' files as imported (upstream/), under both systems
	$(CONTAINER_CMD) run $(PODMAN_RUN_FLAGS) --rm $(RUN_FLAGS) -e EOPL_TREE=upstream $(CONTAINER_NAME) /usr/local/bin/shell.sh \
		-c 'status=0; bash entrypoint/test.sh chez || status=1; bash entrypoint/test.sh gambit || status=1; exit $$status'

.PHONY: diff-upstream
diff-upstream: ## List which files of src/ and tests/ differ from their originals in upstream/ (runs on the host)
	bash tools/diff-against-upstream.sh

.PHONY: versions
versions: image ## Print the version of every Scheme system in the image
	$(CONTAINER_CMD) run $(PODMAN_RUN_FLAGS) --rm $(RUN_FLAGS) $(CONTAINER_NAME) /usr/local/bin/shell.sh \
		-c 'exec bash entrypoint/scheme-versions.sh'

.PHONY: image-export
image-export: ## Save the built image to a timestamped tar in the repository root
	$(CONTAINER_CMD) save $(CONTAINER_NAME) -o $(CONTAINER_NAME)-$(shell date +%m-%d-%Y_%H-%M-%S).tar

.PHONY: image-import
image-import: ## Load an image tar: make image-import FILE=foo.tar
	@test -n "$(FILE)" || { echo 'usage: make image-import FILE=foo.tar' >&2; exit 1; }
	$(CONTAINER_CMD) load -i $(FILE)

.PHONY: help
help: ## Show this help
	@grep --extended-regexp '^[a-zA-Z0-9_-]+:.*?## .*$$' $(MAKEFILE_LIST) \
		| awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-30s\033[0m %s\n", $$1, $$2}'

.PHONY: format
format: format-markdown ## Format the repo (its Markdown, with mdformat)

.PHONY: format-markdown
format-markdown: image ## Rewrap the repo's Markdown to 88 columns (mdformat in the image; .mdformat.toml)
	$(CONTAINER_CMD) run $(PODMAN_RUN_FLAGS) --rm --entrypoint /bin/bash \
		-v $(CURDIR):/markdown:z -w /markdown $(CONTAINER_NAME) \
		entrypoint/format-markdown.sh
