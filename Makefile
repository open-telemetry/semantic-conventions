PWD := $(shell pwd)

# Determine OS & Arch for specific OS only tools on Unix based systems
OS := $(shell uname | tr '[:upper:]' '[:lower:]')
ifeq ($(OS),darwin)
	SED ?= gsed
else
	SED ?= sed
endif

TOOLS_DIR := $(PWD)/internal/tools

CHLOGGEN_BINARY=bin/chloggen
CHLOGGEN = $(TOOLS_DIR)/$(CHLOGGEN_BINARY)
CHLOGGEN_CONFIG  := .chloggen/config.yaml

# From where to resolve the containers (e.g. "otel/weaver").
CONTAINER_REPOSITORY=docker.io

# Per container overrides for the repository resolution.
WEAVER_CONTAINER_REPOSITORY=$(CONTAINER_REPOSITORY)
OPA_CONTAINER_REPOSITORY=$(CONTAINER_REPOSITORY)

# Versioned, non-qualified references to containers used in this Makefile.
# These are parsed from dependencies.Dockerfile so dependabot will autoupdate
# the versions of docker files we use.
VERSIONED_WEAVER_CONTAINER_NO_REPO=$(shell cat dependencies.Dockerfile | awk '$$4=="weaver" {print $$2}')
VERSIONED_OPA_CONTAINER_NO_REPO=$(shell cat dependencies.Dockerfile | awk '$$4=="opa" {print $$2}')

# Fully qualified references to containers used in this Makefile. These
# include the container repository, so that the build will work with tools
# like "podman" with a default "/etc/containers/registries.conf", where
# a default repository of "docker.io" is not assumed. This is intended to
# eliminate errors from podman such as:
#
#    Error: short-name "otel/weaver:v1.2.3" did not resolve to an alias
#    and no unqualified-search registries are defined in "/etc/containers/registries.conf"
WEAVER_CONTAINER=$(WEAVER_CONTAINER_REPOSITORY)/$(VERSIONED_WEAVER_CONTAINER_NO_REPO)
OPA_CONTAINER=$(OPA_CONTAINER_REPOSITORY)/$(VERSIONED_OPA_CONTAINER_NO_REPO)

# Determine if "docker" is actually podman
DOCKER_VERSION_OUTPUT := $(shell docker --version 2>&1)
PODMAN_REFERENCES := $(shell echo $(DOCKER_VERSION_OUTPUT) | grep -ic podman)

ifneq ($(strip $(DOCKER_VERSION_OUTPUT)),)
ifeq ($(PODMAN_REFERENCES),0)
    DOCKER_COMMAND := docker
endif
endif

ifndef DOCKER_COMMAND
    ifneq ($(strip $(shell podman --version 2>&1)),)
        DOCKER_COMMAND := podman
    endif
endif

# Only warn once both autodetect paths have failed. The previous
# condition printed the warning whenever DOCKER_COMMAND *was* set
# (i.e. docker or podman had been found), so every container target
# on a working machine emitted a spurious "Neither docker nor podman
# can be executed" line (#3626).
ifndef DOCKER_COMMAND
    $(info Neither docker nor podman can be executed. Did you install and configure one of them to be used?)
endif

# Debug printing
ifdef DEBUG
$(info Docker version output: $(DOCKER_VERSION_OUTPUT))
$(info Podman references in docker version output: $(PODMAN_REFERENCES))
$(info Using command: $(DOCKER_COMMAND))
endif

DOCKER_RUN=$(DOCKER_COMMAND) run
DOCKER_USER=$(shell id -u):$(shell id -g)
DOCKER_USER_IS_HOST_USER_ARG=-u $(DOCKER_USER)
ifeq ($(DOCKER_COMMAND),podman)
 # On podman, additional arguments are needed to make "-u" work
 # correctly with the host user ID and host group ID.
 #
 #      Error: OCI runtime error: crun: setgroups: Invalid argument
 DOCKER_USER_IS_HOST_USER_ARG=--userns=keep-id -u $(DOCKER_USER)
endif


# TODO: add `yamllint` step to `all` after making sure it works on Mac.
.PHONY: all
all: install-tools markdownlint misspell table-check schema-check check-file-and-folder-names-in-docs check-yaml-extension markdown-link-check

.PHONY: check-file-and-folder-names-in-docs
check-file-and-folder-names-in-docs:
	@found=`find docs -name '*_*'`; \
	if [ -n "$$found" ]; then \
		echo "Error: Underscores found in doc file or folder names, use hyphens instead:"; \
		echo $$found; \
		exit 1; \
	fi

.PHONY: check-yaml-extension
check-yaml-extension:
	@found=`find model -name '*.yml'`; \
	if [ -n "$$found" ]; then \
		echo "Error: Use the .yaml extension for model files, not .yml:"; \
		echo $$found; \
		exit 1; \
	fi

.PHONY: misspell
misspell:
	@if ! npm ls cspell; then npm ci --ignore-scripts; fi
	npx --no -- cspell . --no-progress

.PHONY: textlint
textlint:
	@if ! npm ls textlint; then npm ci --ignore-scripts; fi

	@if [ "$(format)" = "github" ]; then \
		npx --no -- textlint --format github .; \
	else \
		npx --no -- textlint .; \
	fi

.PHONY: textlint-correction
textlint-correction:
	@if ! npm ls textlint; then npm ci --ignore-scripts; fi
	npx --no -- textlint --fix .

.PHONY: normalized-link-check
# NOTE: Search "model/*/**" rather than "model" to skip `model/README.md`, which
# contains valid occurrences of `../docs/`.
normalized-link-check:
	@if grep -R '\.\./docs/' docs model/*/**; then \
		echo "\nERROR: Found occurrences of '../docs/'; see above."; \
		echo "       Remove the '../docs/' from doc page links referencing doc pages."; \
		exit 1; \
	else \
		echo "Normalized-link check passed."; \
	fi

.PHONY: markdown-link-check
markdown-link-check: normalized-link-check spec-link-redirect-check
	.github/scripts/link-check.sh $(FILES)

.PHONY: markdown-link-check-local-only
markdown-link-check-local-only: normalized-link-check
	.github/scripts/link-check.sh --local-links-only $(FILES)

.PHONY: spec-link-redirect-check
spec-link-redirect-check:
	.github/scripts/link-check.sh --config .github/scripts/lychee-spec-links-config.toml $(FILES)

# This target runs doctoc on all files that contain
# a comment <!-- START doctoc -->.
#
# The recommended way to prepare a .md file for doctoc is
# to add these comments:
#
#   <!-- START doctoc -->
#   <!-- END doctoc -->
.PHONY: markdown-toc
markdown-toc:
	@if ! npm ls doctoc; then npm ci --ignore-scripts; fi
	npx --no -- doctoc . --update-only --mintocitems 1 --toc-pragma-style compact --notitle || exit 1;

.PHONY: markdown-toc-check
markdown-toc-check:
	@if ! npm ls doctoc; then npm ci --ignore-scripts; fi
	npx --no -- doctoc . --update-only --mintocitems 1 --toc-pragma-style compact --notitle --dryrun || exit 1;

.PHONY: markdownlint
markdownlint:
	@if ! npm ls markdownlint-cli2; then npm ci --ignore-scripts; fi
	npx --no -- markdownlint-cli2 '**/*.md'

.PHONY: install-yamllint
install-yamllint:
    # Using a venv is recommended
	pip install -U yamllint~=1.37.0

.PHONY: yamllint
yamllint:
	yamllint .

# Generate markdown tables from YAML definitions
# TODO(#3808): re-add `--future` once the markdown templates are switched to v2.
.PHONY: table-generation
table-generation:
	$(DOCKER_RUN) --rm \
		$(DOCKER_USER_IS_HOST_USER_ARG) \
		--mount 'type=bind,source=$(PWD)/templates,target=/home/weaver/templates,readonly' \
		--mount 'type=bind,source=$(PWD)/model,target=/home/weaver/source,readonly' \
		--mount 'type=bind,source=$(PWD)/docs,target=/home/weaver/target' \
		$(WEAVER_CONTAINER) registry update-markdown \
		--registry=/home/weaver/source \
		--param registry_base_url=/docs/registry \
		--templates=/home/weaver/templates \
		--target=markdown \
		/home/weaver/target

# DEPRECATED: Generate attribute registry markdown.
.PHONY: attribute-registry-generation
attribute-registry-generation: registry-generation


# Markdown templates for the registry pages, from opentelemetry-weaver-packages.
WEAVER_PACKAGES_DOCS_TEMPLATES=https://github.com/open-telemetry/opentelemetry-weaver-packages.git@d3d75ce03d8217c0e8fe9373c539d1173018a789[templates/docs]

# Generate registry markdown (attribute and entity pages from weaver-packages,
# plus cross-namespace index pages from templates/registry/index).
# The output folder is wiped first so pages of removed namespaces don't linger.
.PHONY: registry-generation
registry-generation:
	find docs/registry -mindepth 1 -delete
	$(DOCKER_RUN) --rm \
		$(DOCKER_USER_IS_HOST_USER_ARG) \
		--env USER=weaver \
		--env HOME=/home/weaver \
		-v $(shell mktemp -d):/home/weaver/.weaver \
		--mount 'type=bind,source=$(PWD)/model,target=/home/weaver/source,readonly' \
		--mount 'type=bind,source=$(PWD)/.weaver.toml,target=/home/weaver/.weaver.toml,readonly' \
		--mount 'type=bind,source=$(PWD)/templates/registry/registry-params.yaml,target=/home/weaver/registry-params.yaml,readonly' \
		--mount 'type=bind,source=$(PWD)/docs,target=/home/weaver/target' \
		$(WEAVER_CONTAINER) registry generate \
		  --v2 \
		  --registry=/home/weaver/source \
		  --templates="$(WEAVER_PACKAGES_DOCS_TEMPLATES)" \
		  --params=/home/weaver/registry-params.yaml \
		  markdown \
		  /home/weaver/target/registry/
	$(DOCKER_RUN) --rm \
		$(DOCKER_USER_IS_HOST_USER_ARG) \
		--mount 'type=bind,source=$(PWD)/templates,target=/home/weaver/templates,readonly' \
		--mount 'type=bind,source=$(PWD)/model,target=/home/weaver/source,readonly' \
		--mount 'type=bind,source=$(PWD)/.weaver.toml,target=/home/weaver/.weaver.toml,readonly' \
		--mount 'type=bind,source=$(PWD)/templates/registry/registry-params.yaml,target=/home/weaver/registry-params.yaml,readonly' \
		--mount 'type=bind,source=$(PWD)/docs,target=/home/weaver/target' \
		$(WEAVER_CONTAINER) registry generate \
		  --v2 \
		  --registry=/home/weaver/source \
		  --templates=/home/weaver/templates \
		  --params=/home/weaver/registry-params.yaml \
		  index \
		  /home/weaver/target/registry/

# Check if current markdown tables differ from the ones that would be generated from YAML definitions (weaver).
# TODO(#3808): re-add `--future` once the markdown templates are switched to v2.
.PHONY: table-check
table-check:
	$(DOCKER_RUN) --rm \
     	$(DOCKER_USER_IS_HOST_USER_ARG) \
		--mount 'type=bind,source=$(PWD)/templates,target=/home/weaver/templates,readonly' \
		--mount 'type=bind,source=$(PWD)/model,target=/home/weaver/source,readonly' \
		--mount 'type=bind,source=$(PWD)/docs,target=/home/weaver/target,readonly' \
		$(WEAVER_CONTAINER) registry update-markdown \
		--registry=/home/weaver/source \
		--param registry_base_url=/docs/registry \
		--templates=/home/weaver/templates \
		--target=markdown \
		--dry-run=true \
		/home/weaver/target

.PHONY: schema-check
schema-check:
	$(TOOLS_DIR)/schema_check.sh

# Run all checks in order of speed / likely failure.
# As a last thing, run attribute registry generation and git-diff for differences.
.PHONY: check
check: misspell markdownlint markdown-toc-check markdown-link-check check-policies registry-generation check-yaml-extension
	@echo "All checks complete"

# Attempt to fix issues / regenerate tables.
.PHONY: fix
fix: table-generation registry-generation textlint-correction markdown-toc
	@echo "All autofixes complete"

.PHONY: install-tools
install-tools:
	npm ci --ignore-scripts
	@echo "All tools installed"

$(CHLOGGEN):
	cd $(TOOLS_DIR) && go build -o $(CHLOGGEN_BINARY) go.opentelemetry.io/build-tools/chloggen

FILENAME?=$(shell git branch --show-current)
.PHONY: chlog-new
chlog-new: $(CHLOGGEN)
	$(CHLOGGEN) new --config $(CHLOGGEN_CONFIG) --filename $(FILENAME)

.PHONY: chlog-validate
chlog-validate: $(CHLOGGEN)
	$(CHLOGGEN) validate --config $(CHLOGGEN_CONFIG)

.PHONY: chlog-preview
chlog-preview: $(CHLOGGEN)
	$(CHLOGGEN) update --config $(CHLOGGEN_CONFIG) --dry

.PHONY: chlog-update
chlog-update: $(CHLOGGEN)
	$(CHLOGGEN) update --config $(CHLOGGEN_CONFIG) --version $(VERSION)

# Updates the areas (registry yaml file names) on all ISSUE_TEMPLATE
# files that have the "area" dropdown field
.PHONY: generate-gh-issue-templates
generate-gh-issue-templates:
	mkdir -p $(TOOLS_DIR)/bin
	$(DOCKER_RUN) --rm \
	$(DOCKER_USER_IS_HOST_USER_ARG) \
	--mount 'type=bind,source=$(PWD)/internal/tools/scripts/registry,target=/home/weaver/templates,readonly' \
	--mount 'type=bind,source=$(PWD)/model,target=/home/weaver/source,readonly' \
	--mount 'type=bind,source=$(TOOLS_DIR)/bin,target=/home/weaver/target' \
	$(WEAVER_CONTAINER) registry generate \
		--registry=/home/weaver/source \
		--templates=/home/weaver/templates \
		--v2 \
		areas \
		/home/weaver/target
	$(TOOLS_DIR)/scripts/update-issue-template-areas.sh $(PWD)/internal/tools/bin/areas.txt

# A previous iteration of calculating "LATEST_RELEASED_SEMCONV_VERSION"
# relied on "git describe". However, that approach does not work with
# light-weight developer forks/branches that haven't synced tags. Hence the
# more complex implementation of this using "git ls-remote".
#
# The output of "git ls-remote" looks something like this:
#
#    e531541025992b68177a68b87628c5dc75c4f7d9        refs/tags/v1.21.0
#    cadfe53949266d33476b15ca52c92f682600a29c        refs/tags/v1.22.0
#    ...
#
# .. which is why some additional processing is required to extract the
# latest version number and strip off the "v" prefix.
LATEST_RELEASED_SEMCONV_VERSION := $(shell git ls-remote --tags https://github.com/open-telemetry/semantic-conventions.git | cut -f 2 | sort --reverse | head -n 1 | tr '/' ' ' | cut -d ' ' -f 3 | $(SED) 's/v//g')
# Most semantic-convention check policies live in the opentelemetry-weaver-packages
# repository (see https://github.com/open-telemetry/opentelemetry-weaver-packages/tree/main/policies/check).
# Only checks that are NOT provided upstream are kept locally under ./policies (see policies/README.md).
#
# TODO: use tag and add it to renovate once weaver-packages is released.
WEAVER_PACKAGES_REPO=https://github.com/open-telemetry/opentelemetry-weaver-packages.git@de1850842ad02d2862545f37f8c5c53b5b77376a
.PHONY: check-policies
check-policies:
	$(DOCKER_RUN) --rm \
	    $(DOCKER_USER_IS_HOST_USER_ARG) \
		--env USER=weaver \
		--env HOME=/home/weaver \
		-v $(shell mktemp -d):/home/weaver/.weaver \
		--mount 'type=bind,source=$(PWD)/policies,target=/home/weaver/policies,readonly' \
		--mount 'type=bind,source=$(PWD)/model,target=/home/weaver/source,readonly' \
		--mount 'type=bind,source=$(PWD)/.weaver.toml,target=/home/weaver/.weaver.toml,readonly' \
		${WEAVER_CONTAINER} registry check \
		--v2 \
		--config=/home/weaver/.weaver.toml \
		--registry=/home/weaver/source \
		--baseline-registry=https://github.com/open-telemetry/semantic-conventions/archive/refs/tags/v$(LATEST_RELEASED_SEMCONV_VERSION).zip[model] \
		--policy=/home/weaver/policies \
		--policy="$(WEAVER_PACKAGES_REPO)[policies/check/naming_conventions]" \
		--policy="$(WEAVER_PACKAGES_REPO)[policies/check/stability]" \
		--policy="$(WEAVER_PACKAGES_REPO)[policies/check/entity_associations]" \
		--policy="$(WEAVER_PACKAGES_REPO)[policies/check/backwards-compatibility]"

# Test rego policies
.PHONY: test-policies
test-policies:
	$(DOCKER_RUN) --rm $(DOCKER_USER_IS_HOST_USER_ARG) -v $(PWD)/policies:/policies -v $(PWD)/policies_test:/policies_test \
	${OPA_CONTAINER} test \
    --var-values \
	--explain fails \
	/policies \
	/policies_test

.PHONY: check-dead-yaml
check-dead-yaml:
	mkdir -p $(TOOLS_DIR)/bin
	$(DOCKER_RUN) --rm \
	$(DOCKER_USER_IS_HOST_USER_ARG) \
	--mount 'type=bind,source=$(PWD)/internal/tools/scripts/registry,target=/home/weaver/templates,readonly' \
	--mount 'type=bind,source=$(PWD)/model,target=/home/weaver/source,readonly' \
	--mount 'type=bind,source=$(TOOLS_DIR)/bin,target=/home/weaver/target' \
	$(WEAVER_CONTAINER) registry generate \
		--registry=/home/weaver/source \
		--templates=/home/weaver/templates \
		--v2 \
		signal-groups \
		/home/weaver/target
	$(TOOLS_DIR)/scripts/find-dead-yaml.sh $(PWD)/internal/tools/bin/signal-groups.txt $(PWD)/docs

# Builds the development registry release assets (all stability levels):
#   manifest-dev.yaml  publication manifest, served at the schema URL
#   registry-dev.yaml  resolved registry that the manifest points to
# The -dev suffix leaves room for stable assets in the same GitHub release.
# Weaver always writes manifest.yaml and resolved.yaml, so they are renamed.
DEV_PUBLICATION_SCHEMA_OUTPUT ?= $(TOOLS_DIR)/bin/publication-schema-dev/$(VERSION)-dev
.PHONY: generate-publication-schema-dev
generate-publication-schema-dev:
	$(if $(strip $(RESOLVED_REGISTRY_URI)),,$(error Set RESOLVED_REGISTRY_URI to the future registry-dev.yaml release asset URL))
	@echo '$(VERSION)' | grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+$$' || \
		{ echo 'Set VERSION to the release version, e.g. make generate-publication-schema-dev VERSION=1.45.0'; exit 1; }
	rm -rf "$(DEV_PUBLICATION_SCHEMA_OUTPUT)"
	mkdir -p "$(DEV_PUBLICATION_SCHEMA_OUTPUT)/weaver"
	sed 's|^schema_url:.*$$|schema_url: https://opentelemetry.io/schemas/semconv-dev/$(VERSION)-dev|' \
		model/manifest.yaml > "$(DEV_PUBLICATION_SCHEMA_OUTPUT)/source-manifest.yaml"
	$(DOCKER_RUN) --rm \
		$(DOCKER_USER_IS_HOST_USER_ARG) \
		--mount 'type=bind,source=$(PWD)/model,target=/home/weaver/source,readonly' \
		--mount 'type=bind,source=$(abspath $(DEV_PUBLICATION_SCHEMA_OUTPUT))/source-manifest.yaml,target=/home/weaver/source/manifest.yaml,readonly' \
		--mount 'type=bind,source=$(abspath $(DEV_PUBLICATION_SCHEMA_OUTPUT))/weaver,target=/home/weaver/target' \
		$(WEAVER_CONTAINER) registry package \
		--v2 \
		--registry=/home/weaver/source \
		--resolved-registry-uri='$(RESOLVED_REGISTRY_URI)' \
		--output=/home/weaver/target
	mv "$(DEV_PUBLICATION_SCHEMA_OUTPUT)/weaver/manifest.yaml" "$(DEV_PUBLICATION_SCHEMA_OUTPUT)/manifest-dev.yaml"
	mv "$(DEV_PUBLICATION_SCHEMA_OUTPUT)/weaver/resolved.yaml" "$(DEV_PUBLICATION_SCHEMA_OUTPUT)/registry-dev.yaml"
	rm -rf "$(DEV_PUBLICATION_SCHEMA_OUTPUT)/weaver"

NEXT_SEMCONV_VERSION ?= next
.PHONY: generate-schema-next
generate-schema-next:
	mkdir -p $(TOOLS_DIR)/bin
	$(DOCKER_RUN) --rm \
	$(DOCKER_USER_IS_HOST_USER_ARG) \
	--env USER=weaver \
	--env HOME=/home/weaver \
	-v $(shell mktemp -d):/home/weaver/.weaver \
	--mount 'type=bind,source=$(PWD)/internal/tools/scripts,target=/home/weaver/templates,readonly' \
	--mount 'type=bind,source=$(PWD)/model,target=/home/weaver/source,readonly' \
	--mount 'type=bind,source=$(TOOLS_DIR)/bin,target=/home/weaver/target' \
	$(WEAVER_CONTAINER) registry diff \
		--registry=/home/weaver/source \
		--baseline-registry=https://github.com/open-telemetry/semantic-conventions/archive/refs/tags/v$(LATEST_RELEASED_SEMCONV_VERSION).zip[model] \
		--diff-format yaml \
		--diff-template /home/weaver/templates/schema-diff \
		--output /home/weaver/target
		# --param next_version=$(NEXT_SEMCONV_VERSION)
	$(TOOLS_DIR)/scripts/generate-schema-next.sh $(NEXT_SEMCONV_VERSION) $(LATEST_RELEASED_SEMCONV_VERSION) $(TOOLS_DIR)/bin/schema-diff.yaml
	@tmp_file=$$(mktemp); \
	$(SED) 's|^schema_url: https://opentelemetry.io/schemas/.*$$|schema_url: https://opentelemetry.io/schemas/semconv-dev/$(NEXT_SEMCONV_VERSION)-dev|' model/manifest.yaml > "$$tmp_file" && \
	mv "$$tmp_file" model/manifest.yaml || { \
		rm -f "$$tmp_file"; \
		echo "Failed to update schema_url in model/manifest.yaml"; \
		exit 1; \
	};

.PHONY: areas-table-generation
areas-table-generation:
	docker run --rm -v ${PWD}:/repo -w /repo python:3-alpine python internal/tools/scripts/update-areas-table.py --install;

.PHONY: areas-table-check
areas-table-check:
	docker run --rm -v ${PWD}:/repo -w /repo python:3-alpine python internal/tools/scripts/update-areas-table.py --install --check;

.PHONY: generate-all
generate-all: table-generation registry-generation areas-table-generation generate-gh-issue-templates
