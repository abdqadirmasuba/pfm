
rootProject.name = "pfm"

include("modules:identity")
include("modules:budget")
include("modules:income")
include("modules:expense")
include("modules:accounts")
include ("assembly:pfm-server")
include ("tools:db-codegen")
include("platform:platform-kernel")
