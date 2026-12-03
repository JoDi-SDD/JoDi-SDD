# skill-frontmatter.awk: rewrite a SKILL.md for the core tarball, so that its
# frontmatter has only the keys the Agent Skills format allows. A top-level
# argument-hint (which Claude Code reads there, and the format rejects) moves
# under metadata, double-quoted, since strictyaml rejects unquoted flow-style
# text like [spec ID]. A value already in double quotes is kept as it is. An
# existing metadata block gets the hint; there is never a second metadata key.
# Nothing else changes. Usage: awk -f skill-frontmatter.awk SKILL.md
# POSIX awk: it runs in bundle.sh on Linux, macOS, and Git Bash.

function quoted(v) {
  if (v ~ /^".*"$/) return v
  gsub(/\\/, "\\\\", v); gsub(/"/, "\\\"", v)
  return "\"" v "\""
}

NR == 1 && $0 == "---" { fm = 1; print; next }
fm && $0 == "---" {
  # End of the frontmatter: write what was held, with the hint in metadata.
  for (i = 1; i <= n; i++) {
    print held[i]
    if (hint != "" && held[i] == "metadata:") { print "  argument-hint: " quoted(hint); hint = "" }
  }
  if (hint != "") { print "metadata:"; print "  argument-hint: " quoted(hint) }
  fm = 0; print; next
}
fm && /^argument-hint:/ { v = $0; sub(/^argument-hint:[ \t]*/, "", v); sub(/[ \t]+$/, "", v); hint = v; next }
fm { held[++n] = $0; next }
{ print }
