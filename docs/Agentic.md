# Agentic development

Instructions on how to use Claude Code on a VM.


## Setting up Claude Code

### Preparation

For agentic work, 12GB per VM is a decent amount, 8GB is not. You might need to raise the default of the VM's to do agentic work.

### Installing

>Within the VM.

```
$ curl -fsSL https://claude.ai/install.sh | bash
```

Test:

```
$ claude --version
2.1.327 (Claude Code)
```


## Watershed: Claude Pro vs. Anthropic Console

You can use Claude Code with either of two Anthropic offerings. Their intended audience, cost profile etc. are different but the underlying model(s) are the same.

||billing|sign-in|use case|access control|use restrictions|
|---|---|---|---|---|---|
|Claude Pro|subscription|OAuth via browser|individual developer|coarse|5h rolling window|
|Anthropic Console|credits|API keys|organizations, headless use (e.g. CI/CD)|fine|credit balance; rate limits|

>There are also other differences. The Anthropic Console is intended for *organisations* with *teams* and multiple users. The Claude Pro is intended for individual users and lacks access management tools.

You may already have one of these. If you don't, pick either. Instructions on authentication (below) differ based on your choice.

## Common start

```
$ claude
[...]
Welcome to Claude Code v2.1.327 
..........................................................

     
                                 
            ░░░░░░                        
    ░░░   ░░░░░░░░░░                      
   ░░░░░░░░░░░░░░░░░░░    
                                             
                           ░░░░                     ██
                         ░░░░░░░░░░               ██▒▒██
                                            ▒▒      ██   ▒
       █████████                          ▒▒░░▒▒      ▒ ▒▒
      ██▄█████▄██                           ▒▒         ▒▒
       █████████                           ░          ▒
.......█ █   █ █..........................░..........▒....

 Let's get started.

```

```
Select login method:
 
 ❯ 1. Claude account with subscription · Individual, Team, or Enterprise
   2. Anthropic Console account · API usage billing
   3. 3rd-party platform · Bedrock, Microsoft Foundry, Google Vertex AI
```

## 1. Claude account with subsciption

You'll get a URL:

```
https://claude.ai/oauth/authorize?z-IoZqNg0hhDM9d9SqtndxIRZPilt7dKYaLeYpy6VYT6g
```

<!-- was:
You'll get a longish URL:

```
https://claude.com/cai/oauth/authorize?code=true&client_id=9d1c[...]&redirect_uri=https[...]
```
-->

- Open [claude.ai](https://claude.ai) in a host side browser and log in.
- Copy-paste the URL to that browser

	>NOTE! Within a Claude terminal session, **you must press `Fn` in addition to mouse gestures**, for normal marking and copy-paste to work. For example, to copy the URL:
	>
	>`Fn` + triple-click with mouse; `Cmd`-C.
	>
	>Then paste.

	![](.images/claude-enable.png)

	Allow the access if you feel like it, and you'll get a code to give back to the terminal.

- You will now see:

	```
	Accessing workspace:

	/home/lima
	```

	Select "No, exit". Claude is now authenticated and it's best you start it within the *work folder*.
  

## 2. Anthropic Console account

*...tbd...*

>The author does not use this. Contributions are welcome.


## Session

```
$ cd {your project folder}
```

```
$ claude
[...]
 Accessing workspace:

 /home/lima/abc


```

While teaching to co-work with Claude is something this author is only beginning, here are some early tips:

- Use *another conversational AI* to plan how to use Claude. It can even suggest prompts, and generally lead the path like someone who already knows it.
- Have *two terminals open* to the VM: one per Claude, one for your own work.
- Naturally, you can also edit the files host-side, in the IDE, and e.g. use its Git viewer to see the suggested changes.


## Updating `claude` CLI

It automatically sees updates, and suggests you to `/update` to bring them in. 


## Notes

### Copy-paste from the Claude terminal

Claude TUI (Terminal UI) grabs your mouse events. This allows you e.g. to scroll the output via mouse.

However, it also means that you *won't be able to paint text* for copy-pasting.

Do this:

Press and hold `Fn` while painting the text (Apple Terminal). This bypasses mouse event forwarding and you'll be able to copy.

>You can also switch off the Terminal's mouse event forwarding by `Cmd` + `R` (View / Enable mouse reporting).


## Session persistence

Agentic coding sessions may last past your VM's lifespan, so it's good for you to know how to make Claude's sessions and memory *persistent* - by storing them on the host filesystem.

Claude Code stores its memory in:

```
/home/lima/.claude/projects/
...
└── -home-lima-def	# def = project folder, e.g. `/home/lima/def`
    ├── 1e793267-f927-471f-8920-bf9e48dad755
    │   └── tool-results
    │       └── bb3pcgfyb.txt
    ├── 1e793267-f927-471f-8920-bf9e48dad755.jsonl
    ├── e80a2127-c151-4274-88e5-9e9a4b8ab0ee
    │   └── tool-results
    │       ├── b6gz8r38q.txt
    │       ├── bc3hbk74q.txt
    │       ├── bdk1ilbp6.txt
    │       └── byvnatstb.txt
    ├── e80a2127-c151-4274-88e5-9e9a4b8ab0ee.jsonl
    └── memory
        ├── MEMORY.md
        ├── project-scope-and-upstream.md
        └── protocol-notes-in-docs.md
```

Other worthy paths to save:

- `/home/lima/.claude/skills/`

By default, you'd lose these when switching VM's.

To keep:

- create a host-side place for such info:

	e.g. 
	- `~/.VM-state/claude/projects`
	- `~/.VM-state/claude/skills`

	<!-- #hidden
	>Note: Also `~/.claude/settings.json` might be eligible, but Lima VM only shares folders.
	-->

>Note: Claude uses names under such folders. You can *point multiple VMs* to the same host-side folder, but if you plan to launch *multiple VM's* with the same path (e.g. working on a monorepo with two different toolchains) it may be best to have separate host-side folders.

- exit possible Claude sessions (`/exit`)

- Copy **existing** history to the host-side folders

	This needs to be done while the VM is running.

	>You can skip this if you haven't yet used `claude` within the VM.
	
	```
	% limactl copy -r edge-vm:/home/lima/.claude/projects ~/.VM-state/claude/
	% limactl copy -r edge-vm:/home/lima/.claude/skills ~/.VM-state/claude/
	```

	NOTE! Merging different VM's Claude folders should work, as long as **you don't use the same folder name in two VM's**. See below for further hints - and please find your own way to do the persistence - this is providing an initial setup.

<!-- 'plans' intentionally left to be VM-internal (not persistent).
-->

- edit the VM's mounts (`limactl edit {vm-name}`), to include:

	```
	  - location: "~/.VM-state/claude/projects"
	    mountPoint: "{{.Home}}/.claude/projects"
	    writable: true
	  - location: "~/.VM-state/claude/skills"  
	    mountPoint: "{{.Home}}/.claude/skills"  
	    writable: true
	```

- restart the VM

- continue a Claude session

	```
	$ cd {project folder}
	
	$ claude --continue
	```


## Working with a monorepo

If you have a use case which involves *multiple agents* on the *same path* (which becomes their Claude cache key for `projects`), the above arrangement fails.

The author does this, instead:

- uses [git worktree](https://git-scm.com/docs/git-worktree) for separating the different aspects of the repo, *already on host side*:

	|folder|branch|Agent's focus|
	|---|---|---|
	|`Aerie`|`main`|
	|`Aerie.server`|`server`|server development: `stable` Rust, PC|
	|`Aerie.edge`|`edge`|embedded firmware: `nightly` Rust, ESP32-C6 devkit|

	While the same agent could possibly do both server and edge development, without choking, it's easier for humans to keep such sub-domains separate. There is nothing in this arrangement that disallows changes from creeping to the "neighbouring" side - or dealing with common files. It's just three manifestations of three separate git branches, all at once.
	
The *side effect* of this is that now the host folder can be mounted as `~/Aerie.server` and `~/Aerie.edge` - creating different Claude cache keys and thus, keeping collisions from happening.


## VM-wide Claude settings

Here's a suggestion for global (all projects) settings:

`~/.claude/settings.json`

```
{
  "theme": "auto",
  "enabledPlugins": {
    "cc-plugin-plan@builtin": false
  },
  "defaultMode": "plan"
}
```

---

The author continues to experiment with such workflows. If you find good tunings, please share them as a PR. 🌞

