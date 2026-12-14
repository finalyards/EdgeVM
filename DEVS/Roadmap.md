# Roadmap

*Short description of the where the author came, where we are now (and perhaps of the future).*


## The original aim 🥅

It would be nice to have a *descriptive* way that defines the tools needed to work on a certain repository. This would make it easier for newcomers to get started, and document the *actual* minimal set of tools and libraries used.

Considered:

- Docker; just don't like to tie into its ecosystem. (Docker Compose is basically what I'm after, though.)
- Canonical's Multipass; have used for a while; liked but it is hardly maintained...

Come Lima VM.

This has everything (well, except for selective USB pass-through).

## Use case: plain

In this mode, one runs an IDE *host side*, the sources as shared with the VM; all build and pulling in dependencies happens client side.

This works. The author already had experience of the workflow with Multipass, so certain optimizations (keeping Rust/Cargo's `target` in a native folder; doing the same for `npm` `node_modules` were known to him).

⭐️⭐️⭐️⭐️

## Use case: Remote Development

It's difficult to describe when this is needed. It may be some IDE code completion working weird; may be something else. But the *option* of being able to install and run a Remote Development instance within the VM sounds solid enough.


## Use case: LLM sandbox

Running e.g. Claude Code within the VM now seems fully functional.

Sandboxing is the benefit. The agent should not have other means of seeing one's host side account, except the explicitly shared source folders.

**CAUTION!** As always with sandboxes, there may be ways around. But this is enough to make the author feel *relaxed*, working with an agent!!! ⛳️🧚‍♀️


## Design decisions

1. **One VM** to serve multiple, similar projects.

	Having a declaration attached to each project would easily become elaborate (think: GitHub Actions), since *also maintaining the VM definition* takes time. It would also distribute changes across multiple repos.
	
	Also, this emerges from the realization that there are only a limited number of VM *types* a developer normally uses.
	
	- embedded applications (target `devkit`)
	- desktop applications
	- cloud applications

	What *really* anchored the choice was realizing the size of some development environments (ESP-IDF, IntelliJ Remote Development client). Having a VM per-repo would eat **way more** host resources, than having one per VM type.

2. Visitor should be able to do **native development** (in Linux) is they so wish.

	There's few things more annoying than "install framework X first"... That slows things down, and reduces a visitor's interest in a repo.
	
	Instead. Using EdgeVM requires only a **documentary mention** in a repo, making it a helpful hint instead of a requirement. You can use Docker, or a proper virtualization environment, or native OS.


## Road ahead

The tools are in "production" use, by the author.

- Follow Lima VM releases
- [Issues](https://github.com/finalyards/EdgeVM/issues) (GitHub)

