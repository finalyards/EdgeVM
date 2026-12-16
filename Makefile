# Makefile
#
# Requires:
#	- limactl
#
# Usage:
#	$ [PROGRESS=1] [LOG_LEVEL=info|debug|warn] make {edge|docker|humbug|...}
#
_VM_NAME :=
_VM_USER := lima

# Lima default is 'info' but it's too verbose. Let's do our own default.
#
# Note: 'warn' is awfully quiet. Even when things go wrong, Lima (2.2.0) prefers to list them as INFO.
#		// NOT confirmed with 2.3.0 (unfortunately have not written down such INFO-level warnings; cannot make
#		// an issue with this, either).
#
LOG_LEVEL ?= warn
_LIMACTL_FLAGS := --log-level $(LOG_LEVEL)

ifeq ($(PROGRESS), 1)
  _LIMACTL_FLAGS += --progress
endif

_MAKEFILE := $(lastword $(MAKEFILE_LIST))

_VM_SSH_CONFIG := ~/.lima/$(_VM_NAME)/ssh.config

#---
# Remote Development.
#
# In order to set up Remote Development, IntelliJ IDE (read: Rust Rover) needs the VM to be reachable using the default '~/.ssh/config',
# i.e. it does not support '-F {config file}' parameter (Sep'26).
#
# If you wish to append VM information automatically to '~/.ssh/config' (so Remote Development works), keep this as 1.
#
_REMOTE_READY:=1

# Makefile note: defining multi-line blocks with 'define' + 'export'.
ifeq ($(_REMOTE_READY),1)
define SSH_CONFIG_BLOCK
Match all
Include $(_VM_SSH_CONFIG)
endef
export SSH_CONFIG_BLOCK
endif

# Contents to '{vm name}/custom.mounts.list' if such does not exist.
define CUSTOM_MOUNTS_TEMPLATE
# Folders you'd like to see within the VM's '/home/lima/'.
#
#~/Git/Some			# --> /home/lima/Some
#/Users/you/Other	# --> /home/lima/Other
endef
export CUSTOM_MOUNTS_TEMPLATE

# Template that does not have mounts
_ORIG_YAML:=$(_VM_NAME)/project.yaml

# Actual YAML; includes mounts
_TMP_YAML:=tmp/$(_VM_NAME)-custom.yaml

_CUSTOM_MOUNTS:=$(_VM_NAME)/custom.mounts.list

#---
# Shorthands
#
edge docker humbug:
	@$(MAKE) vm _VM_NAME=$@-vm

#---
# Note: Also creates '_VM_SSH_CONFIG', but we cannot easily express that in 'make' < v4 syntax. Does not matter, trust
#		that it gets done!
#
vm: $(_TMP_YAML) | limactl ssh_exists no_prior_vm
	limactl start --name=$(_VM_NAME) -y $(_LIMACTL_FLAGS) -- $(_TMP_YAML)

	@# Pass only with a spotless provisioning!
	@limactl shell $(_VM_NAME) cloud-init status --wait | grep -q "status: done" || \
	  { \
	    echo -e "\nCloud-init status:\n---"; \
	    limactl shell $(_VM_NAME) cloud-init status --long; \
	    echo "---"; \
	    printf >&2 "\n❗ ERROR: Some provisioning step(s) failed! Check logs with: limactl shell $(_VM_NAME) sudo cat /var/log/cloud-init-output.log\n"; \
	    false; \
	}
	    @#echo -e "\nJust a clip:\n---"; \
	    @#limactl shell $(_VM_NAME) sudo cat /var/log/cloud-init-output.log | grep -E "WARNING|ERROR"; \
	    @#echo "---"; \

	@test -f $(_VM_SSH_CONFIG) || \
	  	{ printf >&2 "❗ERROR: '$(_VM_SSH_CONFIG)' was not produced.\n"; false; }

ifeq ($(_REMOTE_READY),1)
	@$(MAKE) edit_ssh_config
endif

	@# Dive right in!
	@# Note: Prefer 'ssh -F' over 'limactl shell' - this being a policy of Lima VM (tbd. is it though?).
	@ssh -F $(_VM_SSH_CONFIG) lima-$(_VM_NAME)
	@#r @limactl shell $(_VM_NAME)

# Mod a copy:
#	- remove 'mounts: null' (if any)
#	- appends mounts from '$(_CUSTOM_MOUNTS)'
#
$(_TMP_YAML): $(_ORIG_YAML) $(_CUSTOM_MOUNTS) $(_MAKEFILE) sh/mounts-filter.sh
	@sh/mounts-filter.sh $(_CUSTOM_MOUNTS) < $(_ORIG_YAML) \
	  > $@

# Create a template if not there (hints the user that they could use one).
#
$(_CUSTOM_MOUNTS):
	@echo "$$CUSTOM_MOUNTS_TEMPLATE" >> $@

#-- from time the user could provide a name
#r # Demanded if 'VM_NAME' were empty
#r /project.yaml:
#r 	$(error Missing 'VM_NAME', example: make $@ VM_NAME=edge-vm)

limactl:
	@which $@ >/dev/null || \
	  { printf >&2 "❗ ERROR: '$@' not found on PATH.\n"; false; }

# We are okay creating '~/.ssh/config' but not the '~/.ssh' folder itself (access rights etc.).
ssh_exists:
	@[ -d ~/.ssh ] || \
	  { printf >&2 "❗ ERROR: Expected '~/.ssh' to exist.\n"; false; }

# Note: If we move away from Makefile, consider asking the _user_ to edit their '~/.ssh/config' instead of the script/tool
#		doing so. KEEP TOOL EFFECTS LOCAL.   Or make it interactive (ask permission).
#
ifeq ($(_REMOTE_READY),1)
edit_ssh_config:
	@# Append '~/.ssh/config' so one can directly 'ssh' to the VM. Important for IntelliJ Remote Development.
	@grep -q "Include ~/.lima/$(_VM_NAME)/ssh.config" ~/.ssh/config || ( \
    	echo "$$SSH_CONFIG_BLOCK" >> ~/.ssh/config \
    )
	@grep -q "Include ~/.lima/$(_VM_NAME)/ssh.config" ~/.ssh/config || \
    	{ printf >&2 "❗INTERNAL ERROR: didn't modify '~/.ssh/config' properly!\n"; false; }
endif

# Test that '$(_VM_NAME)' does not already exist.
# Lima would give an error if it does, but that error looks ugly. ("FATA[0000] ...")
no_prior_vm:
	@if limactl list $(_VM_NAME) > /dev/null 2>&1; then \
	  printf >&2 "❗ '$(_VM_NAME)' already exists; you need to either 'limactl edit $(_VM_NAME)' or 'limactl delete -f $(_VM_NAME)'.\n"; \
	  false; \
	fi

clean:
	-rm tmp/*.yaml

#---
echo:
	@echo $(_LIMACTL_FLAGS)

.PHONY: edge docker humbug \
	vm limactl edit_ssh_config ssh_exists no_prior_vm clean echo
