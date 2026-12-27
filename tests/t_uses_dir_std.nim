# This file is part of osh-tool.
# SPDX-FileCopyrightText: osh-tool contributors
# SPDX-License-Identifier: AGPL-3.0-or-later

import std/unittest
import ../src/config_cmd_check

# Supply the ratings without requiring osh-dir-std on PATH.
proc runOshDirStd(projRoot: string, args: openArray[string], fileListing: seq[string]): string =
  """[
    {"rating":{"name":"a","factor":0.0},"coverage":{"out":["README.md"]}},
    {"rating":{"name":"b","factor":0.0},"coverage":{"out":["README.md"]}}
  ]"""

include ../src/checks/uses_dir_std

test "all-zero directory ratings return a failed check with its configuration":
  let config = newCheckConfig("uses_dir_std")
  var state = State(
    config: ConfigCmdCheck(checks: {config.id: config}.toOrderedTable),
    projFiles: some(@["README.md"]))
  let res = createGenerator().generate(config).run(state)
  require res.config == config
  check res.kind == CheckResultKind.Bad
  check res.calcCompliance() == 0.0
  check res.isCustomPassed().isNone
