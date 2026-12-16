# Token Efficiency & Minimal Execution Rules

1. **No Unnecessary File Reading**: Never read full files or unrelated files when you already know the structure or target lines. Use targeted line ranges only when strictly required for an edit.
2. **No Unnecessary Extensions or Plugins**: Do not install, search, or invoke extra plugins, extensions, or subagents unless the user explicitly requests them.
3. **Direct Implementation**: Execute the requested phase or fix directly with minimal tool calls, no redundant verification loops, and concise responses.
4. **Stay Strictly Within Scope**: Only modify files directly needed for the user's current request.
