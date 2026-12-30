-- -*- lua -*-
--
-- Lmod modulefile for pbcftools — parallel execution of bcftools for large
-- variant call sets.   https://github.com/zhangge-uc/pbcftools
--
-- This is a worked example, not a drop-in: every site names its modules and
-- lays out its software tree differently. Adapt the three marked EDIT points
-- and check the depends_on names against `module avail`. Nothing else should
-- need changing.
--
-- Install as e.g.  <MODULEPATH>/pbcftools/1.0.2.lua

local name    = "pbcftools"
local version = "1.0.2"

-- EDIT 1: where the release is unpacked. The tree must keep its shipped
-- layout: bin/pbcftools.pl locates lib/PBCFTools/*.pm relative to itself.
local root    = "/usr/local/pbcftools"

whatis("Name        : " .. name)
whatis("Version     : " .. version)
whatis("Category    : bioinformatics, genomics, variant calling")
whatis("Keywords    : VCF, BCF, bcftools, parallel, HPC")
whatis("URL         : https://github.com/zhangge-uc/pbcftools")
whatis("Description : Runs bcftools over genomic regions in parallel, producing the same records as a serial bcftools run.")

help([[
pbcftools ]] .. version .. [[ — parallel execution of bcftools

Splits a bcftools command across genomic regions, runs the chunks concurrently,
and reassembles them in order. The output holds the same records, in the same
order, as a serial bcftools run. Nothing is written to the destination path until every chunk has
succeeded.

Quick start:

    pbcftools.pl view -S samples.txt in.vcf.gz -o out.vcf.gz --p_jobs 16
    pbcftools.pl query -f '%CHROM\t%POS\n' in.vcf.gz -o out.tsv --p_jobs 8

bcftools options work as they normally do; the wrapper adds
its own options under a --p_ prefix (--p_jobs, --p_len, --p_mode, --p_dir).
Run `pbcftools.pl --help` for the full list.

Where the speedup comes from: a single machine with many cores and enough
memory. The LSF and Slurm backends (--p_mode lsf|slurm) exist for work too
large for one node, but scheduler dispatch adds latency per chunk, so for most
jobs local mode on one well-provisioned node is faster.

Requires bcftools on PATH; plot-vcfstats (ships with bcftools) for parallel
`stats`; and the Perl module Parallel::ForkManager for local parallel mode.

Citation:
  Zhang G. pbcftools: parallel execution of bcftools for large variant call
  sets. doi:10.5281/zenodo.21780361
]])

-- EDIT 2: module names as your site spells them. depends_on loads these and
-- reference-counts them, so unloading pbcftools will not strip a bcftools the
-- user loaded themselves. Use prereq() instead if your site requires users to
-- load dependencies explicitly.
--
-- Validated combination on one cluster (2026-09): bcftools/1.21, htslib/1.21,
-- perl/5.28.0. pbcftools needs bcftools >= 1.15 and Perl >= 5.16. If your
-- site's default bcftools predates 1.15, pin a version here instead.
depends_on("bcftools")
depends_on("perl")

-- Some sites require htslib alongside bcftools; others fold it into the
-- bcftools module. Uncomment if yours is the former.
-- depends_on("htslib")

-- EDIT 3: Parallel::ForkManager is the one non-core Perl module pbcftools
-- needs, and it is required for local parallel mode. If it is not already in
-- your site perl, point PERL5LIB at wherever it lives.
-- prepend_path("PERL5LIB", "/usr/local/perl5-site/lib/perl5")

-- pbcftools resolves its own lib/ via FindBin, so PERL5LIB must NOT be set to
-- the tree's lib/ directory, and the entry point must NOT be symlinked onto
-- PATH: FindBin resolves relative to the symlink's directory and the modules
-- then fail to load. Prepend the real bin/ directory, as below, or use a
-- wrapper that execs the absolute path.
--
-- This puts `pbcftools.pl` on PATH. If you would rather users typed
-- `pbcftools`, install a small wrapper of the form
--     #!/bin/bash
--     exec perl <root>/bin/pbcftools.pl "$@"
-- next to the real script (chmod 755) and update the help text above. An
-- Lmod set_alias() would also work interactively, but aliases are not
-- inherited by batch job scripts, so a wrapper is the safer mechanism.
prepend_path("PATH", pathJoin(root, "bin"))

setenv("PBCFTOOLS_ROOT", root)
setenv("PBCFTOOLS_VERSION", version)
