# VHS tape - ios-workflow-claude demo
# Run from the repo root:
#   vhs docs/assets/demo.tape
# Output: docs/assets/demo.gif (~35s)

Output docs/assets/demo.gif

# Overwrite PS1 inherited from the user's shell (oh-my-zsh / starship / etc. break VHS rendering)
Env PS1 "$ "
Env PROMPT_COMMAND ""

Set FontSize 16
Set FontFamily "JetBrains Mono"
Set Width 960
Set Height 620
Set Theme "Dracula"
Set Padding 20
Set TypingSpeed 40ms
Set PlaybackSpeed 1.0

Hide
Type "clear"
Enter
Show

# Beat 1 (0-8s): three installable plugins in one marketplace
Type "cat .claude-plugin/marketplace.json | python3 -c 'import sys,json; [print(p[\"name\"]) for p in json.load(sys.stdin)[\"plugins\"]]'"
Enter
Sleep 4s

# Beat 2 (8-18s): what each plugin ships
Type "ls plugins/*/"
Enter
Sleep 6s

# Beat 3 (18-28s): the install flow (run these inside Claude Code)
Type "echo '/plugin marketplace add carloshpdoc/ios-workflow-claude'"
Enter
Sleep 1s
Type "echo '/plugin install ios-workflow@carloshpdoc-plugins'"
Enter
Sleep 4s

# Beat 4 (28-36s): no setup - values resolved at runtime
Type "head -3 plugins/ios-workflow/commands/open-pr.md"
Enter
Sleep 3s
Type "echo 'No placeholders to fill - scheme, Jira key, and flags are detected or asked at runtime.'"
Enter
Type "echo 'github.com/carloshpdoc/ios-workflow-claude'"
Enter
Sleep 4s
