This folder is the widescreen mod source (schema 3, native ABI 2).

Start with README.md. The 13 handler cull checks are the edits at the end of
edits/widescreen.edits (addresses 0x18cae .. 0x19bd2).

Rebuild the package with:
    segarecomp mod build . --out ../../packages/gunstar-heroes-widescreen-cull.segapatch
