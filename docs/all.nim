## Builds every page in one program: `nim r docs/all.nim`.
## A page is a nimib notebook in docs/ or docs/devlog/; each renders when its module is
## initialised, in import order. A new page or post adds its name here (posts: one per line,
## sorted, so two branches adding a post rarely conflict).
{.warning[UnusedImport]: off.}
import index, roadmap, coverage, api, side_quests, two_compilers, switches, agents, decisions
import devlog/index as devlogIndex
import devlog/a_stage_for_an_array
import devlog/docs_that_cannot_lie
import devlog/how_other_languages_do_arrays
import devlog/tensors_and_arrays_in_nim
import devlog/the_array_api_standard
import devlog/the_referee
import devlog/the_look_iterated
