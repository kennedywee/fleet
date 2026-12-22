# Visuals in a PR description

Use a visual when it answers a reader's question faster than prose. Most small PRs need none.
Attach files the way the `before-and-after` skill does, with `--attach` on `gh`.

## Choose the visual

| The reader asks | Use |
| --- | --- |
| How does it look now? | A before and after screenshot pair, from the `before-and-after` skill |
| How much faster, smaller, or cheaper is it? | A bar chart, from the script below |
| Where does the time or size go? | A stacked bar for before and after, on one scale |
| What happens over time? | A line chart with one line for before and one for after |
| What calls what, or what state comes next? | A `mermaid` code block. GitHub renders it |
| What happens in each case? | A Markdown table |

With one or two numbers, write a sentence. Do not draw a chart.

## Rules for a chart

- **The title is the finding.** Write "Updates use 41% less memory", not "Memory benchmark".
- **Use only numbers that you measured** in this task, or name their source. Never estimate a bar.
- **Show the bad results too.** Include what got slower or larger, and what stayed the same.
- **Start bars at zero.** Gray is before. Blue is after. Write the value next to each bar.
- **Say how you measured.** Name the machine, the build, the commits, and the number of runs.
- **Use a solid white background,** so that the image is readable in GitHub's dark mode.
- **Put every number in the alt text.** Some readers cannot see the image.
- **Follow it with one line of text** that says what the numbers are, for example "Medians of 11
  runs with production builds."

## Draw a before and after bar chart

1. Write the measurements to `/tmp/chart-data.json`:

   ```json
   {
     "title": "The member list opens 2.4× faster",
     "subtitle": "owner/repo, production build",
     "names": { "before": "Today", "after": "With this PR" },
     "rows": [
       {
         "label": "Open the list",
         "note": "10,000 members",
         "unit": "ms",
         "before": 480,
         "after": 200,
         "beforeRange": [465, 502],
         "afterRange": [192, 214]
       }
     ],
     "notes": ["Medians of 11 runs on an Apple M5 Pro", "main at abc1234, this branch at def5678"]
   }
   ```

   `note`, `names`, `subtitle`, `notes`, and the ranges are optional. A range is
   `[lowest, highest]`. Set `"higherIsBetter": true` on a row such as requests per second. The script computes
   the change from the numbers.

2. Run the script with the Playwright helper from the `evidence-driven-testing` skill. Both skills
   are in the same skills folder:

   ```bash
   bash <skills folder>/evidence-driven-testing/scripts/run-playwright.sh \
     <skills folder>/file-pr/scripts/chart.mjs /tmp/chart-data.json /tmp/chart.png
   ```

3. Open the PNG and look at it. Check for cut-off labels, and compare each value with your results.
4. The script prints the alt text. Put it in the image reference: `![<alt text>](/tmp/chart.png)`.
   Pass the same path to `--attach`, so that `gh` replaces it with the uploaded image.

For a stacked bar or a line chart, write a small Playwright script like `chart.mjs` that draws an
HTML page to the same rules, and run it with the same helper. Do not commit the data or the image.

The helper needs Node 20 or newer and Chromium. If it cannot run, use a Markdown table instead.
