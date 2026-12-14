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

Installs Claude Code in `~/.local/bin/claude`. 

Follow the instructions to:

```
$ echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc && source ~/.bashrc
```

Test:

```
$ claude --version
2.1.327 (Claude Code)
```


## Watershed. Claude Pro vs. Anthropic Console

You can use Claude Code with either of two Anthropic offerings. Their intended audience, cost profile etc. are different but the underlying model(s) are the same.

||billing|sign-in|use case|access control|use restrictions|
|---|---|---|---|---|---|
|Claude Pro|subscription|OAuth via browser|individual developer|coarse|5h rolling window|
|Anthropic Console|credits|API keys|organizations, headless use (e.g. CI/CD)|fine|credit balance; rate limits|

>There are also other differences. The Anthropic Console is intended for *organisations* with *teams* and multiple users. The Claude Pro is intended for individual users and lacks access management tools.

You may already have one of these. If you don't, pick either.. Instructions on authentication (below) differ based on your choice.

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

You'll get a longish URL:

```
https://claude.com/cai/oauth/authorize?code=true&client_id=9d1c[...]&redirect_uri=https[...]
```

- Open [claude.ai](https://claude.ai) in a host side browser and log in.
- Copy-paste the URL to that browser

	>NOTE! The author's setup copied the URL *with newlines* (Nov'26). If you get errors, paste it in a note and remove such.
	>
	>- `Cmd`-double-clicking (which normally opens a URL in a text window) did not work.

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


## Session

```
$ cd SLED   # any project folder
```

```
$ claude
[...]
 Accessing workspace:

 /home/lima/idf-embassy


```

While teaching to co-work with Claude is something this author is only beginning, here are some early tips:

- Use another conversational AI to plan how to use Claude. It can even suggest prompts, and generally lead the path like someone who already knows it.

- Have two terminals open to the VM: one per Claude, one for your own work.

- Naturally, you can also edit the files host-side, in the IDE, and e.g. use its diff viewer to see the suggested changes.



## Updating `claude` CLI

Updates automatically, or you can:

```
$ claude update
```



## Notes

### Copy-paste from the Claude terminal

Claude TUI (Terminal UI) grabs your mouse events. This allows you e.g. to scroll the output via mouse.

However, it also means that you *won't be able to paint text* for copy-pasting.

Do this:

Press and hold `Fn` while painting the text (Apple Terminal). This bypasses mouse event forwarding and you'll be able to copy.

>**Alternative: Cmd + R**
>
>![](.images/mouse-reporting.png)
>
>You can also switch off the Terminal's mouse event forwarding by `Cmd` + `R` (View / Enable mouse reporting).


## Advanced

### Carrying the Claude project state over VMs

Claude Code stores its memory in:

```
/home/lima/.claude/projects/
...
└── -home-lima-ezb-node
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

```
/home/lima/.claude/plans/
```

By default, you'd lose these when switching VM's.

To keep:

- create a host-side place for such info:

	e.g. 
	- `~/.EdgeVM-state/claude/projects`
	- `~/.EdgeVM-state/claude/plans`
	- `~/.EdgeVM-state/claude/skills`

	>Note: Also `settings.json` might be eligible, but Lima VM only shares folders (right).
	
	<p/>

	>Note: Claude uses names under such folders. Thus, you can *point multiple VMs* to the same host-side folder. They will likely use different names. 

- exit possible Claude sessions (`/exit`)

- Copy **existing** history to the host-side folders

	```
	% limactl copy -r edge-vm:/home/lima/.claude/projects ~/.EdgeVM-state/claude/
	% limactl copy -r edge-vm:/home/lima/.claude/plans ~/.EdgeVM-state/claude/
	% limactl copy -r edge-vm:/home/lima/.claude/skills ~/.EdgeVM-state/claude/
	```

- edit the VM's mounts, to include:

	```
	  - location: "~/.EdgeVM-state/claude/projects"
	    mountPoint: "{{.Home}}/.claude/projects"
	    writable: true
	  - location: "~/.EdgeVM-state/claude/plans"   
	    mountPoint: "{{.Home}}/.claude/plans"   
	    writable: true
	  - location: "~/.EdgeVM-state/claude/skills"  
	    mountPoint: "{{.Home}}/.claude/skills"  
	    writable: true
```

- restart the VM

- continue a Claude session

	```
	$ ls -al ~/.claude/projects
	```

	```
	$ cd {project folder}
	
	$ claude --continue
	```
