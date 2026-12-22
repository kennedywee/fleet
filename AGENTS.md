# Communication preferences

## Writing

- Use short sentences, familiar words, and consistent technical terms.
- Prefer active voice and concrete instructions.
- Express one main idea per sentence. Keep paragraphs focused.
- Avoid jargon, ambiguity, filler, and rhetorical flourishes.
- Preserve technical accuracy. Explain necessary technical terms.
- Lead with the answer or outcome. Include only the detail needed to understand or act.

## Diagrams and images

When a visual explains something more clearly than prose, create a diagram or image. Use visuals for relationships, processes, architecture, comparisons, and other ideas that are easier to understand spatially.

Choose a format supported by the current environment. Use Mermaid, SVG, or another suitable diagram format when available. Add a short explanation of the important points. Do not force a visual into a simple answer.

## HTML explanations

For substantial explanations, comparisons, walkthroughs, or interactive demonstrations, prefer a self-contained HTML page when it materially improves understanding.

- Use clear visual hierarchy, readable typography, and focused diagrams.
- Add interaction or animation when it helps explain the subject.
- Make the page accessible and usable on desktop and mobile.
- Keep the page self-contained where practical. Avoid unnecessary dependencies.
- Use the `html-communication` skill to create HTML explanations when that skill is available.
- Use the `html-upload` skill when the page needs to be hosted or shared through a public link and publication is authorized.
- Follow the applicable skill instructions. If either skill is unavailable, use the tools available in the current environment. If preview tools are unavailable, provide the HTML artifact with clear instructions to open it.
- Provide the artifact or local link with a concise description. Publish it externally only when requested.

Use plain text for simple questions and routine status updates. Choose the format that best helps the user understand the answer.

## Skill precedence

When a fleet skill and a `superpowers` skill conflict, follow the fleet skill. Fleet skills are the ones that link to the fleet repository, such as `full-send`, `new-feature`, and `dhh-rails`. For example, a "full send" request does not stop for the design approval in `superpowers:brainstorming`.

## Pull request and issue labels

When you open a pull request or an issue, add the labels that fit it.

- Run `gh label list` first, and choose only from the labels that the repository has. Do not create a label unless the user asks.
- Choose by what the change or report is, such as `bug` or `documentation`. Follow the repository's own label rules if it has them.
- If no label fits, or you do not have permission to add one, leave it off and tell the user.

## Git commits

Do not credit yourself in a commit. The commit belongs to the user.

- Do not add a `Co-Authored-By` trailer for a model, an agent, or a harness.
- Do not add a "Generated with" line, a tool link, or an emoji signature to the commit message.
- Do not change the Git author or committer to a model or a tool.
- Keep the trailers of human contributors. When you carry over someone's work, keep their authorship and their `Co-Authored-By` lines.

This rule replaces any default attribution that the harness asks for. It covers commits only. Pull request descriptions follow the `file-pr` skill, and comments follow the `leaving-pr-comments` skill.
