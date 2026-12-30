# Crimpdeq Platform

![Assembled platform](docs/src/images/overview.png)

A parametric OpenSCAD platform that turns the [Crimpdeq](https://github.com/crimpdeq)
portable force sensor into an isometric finger dynamometer, printed
entirely in plastic with no hardware to buy.

## Specifications

- **Edge depths:** 25, 20, 15 and 10 mm, set with two stackable stoppers (5
  and 10 mm).
- **Edge:** level, or unlevel at every depth for either hand with a
  reversible stepped liner that stacks on the stoppers.
- **Palm rest:** 25–85 mm from the outside of the finger lip to the palm face,
  seven positions in 10 mm steps, with the heel level with the fingertips on
  the 20 and 25 mm edges.
- **Phone slot:** phones up to about 13 mm thick in their case, portrait or
  landscape, leaned back 15°.
- **Size:** 431 × 122 mm base (136 mm wide with the keys fitted), 57 mm tall
  at the phone stand.
- **Printing:** no hardware, and supports only under the grip's and the
  anchor block's lugs and the palm rest's wings; the base splits into two
  halves for a 256 mm bed; about 670 g of PETG.
- **Compatibility:** [crimpdeq-case](https://github.com/crimpdeq/crimpdeq-case)
  v4.1.0, v4.0.0, v3.2.0, v3.1.0, v2.0.0 and earlier.

## Documentation

The [book](https://platform.crimpdeq.com) ([source](docs/src/SUMMARY.md)) covers the design requirements, a
step-by-step guide to printing and assembling the parts on a 256 mm printer,
and the development workflow. Build it locally with [mdBook](https://rust-lang.github.io/mdBook/):

```bash
mdbook serve docs
```

## Quick start

Ready-to-print STL files and a Bambu Studio project with the plates laid out
are attached to each
[release](https://github.com/crimpdeq/crimpdeq-platform/releases). To preview
the model or export the parts yourself:

```bash
openscad platform/assembly.scad
bash scripts/export-parts.sh
```

Validate the geometry after any change to the model:

```bash
CHECK_JOBS=4 OPENSCAD_RENDER_FN=24 bash scripts/check-collisions.sh
```

## Safety

Never load the platform above its 46 kg rating, and pull only with both clips
and the key fitted. Printed parts can fail: inspect them before each session
and stop using any part that cracks or deforms.

## License

The [Crimpdeq Non-Commercial Hardware License 1.0](LICENSE) lets you build,
modify and repair the hardware for non-commercial personal use, teaching
or research. You may pay a fabricator to make parts for your own build.
Share files for free with credit, identify changes and keep the same license.
Selling parts, kits or finished devices requires prior written permission.

The bundled Inter font keeps its [SIL Open Font License](platform/fonts/Inter-LICENSE.txt).

Original Crimpdeq documentation and illustrations are licensed under
[CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/). Credit Crimpdeq, indicate changes and share
adaptations under the same license for non-commercial use. Third-party
material retains its own terms.
