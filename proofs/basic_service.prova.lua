--- Render-verification suite for the Java basic service archetype: the render lays out a bootable
--- service with no domain, leaves no template marker behind, and its manifests parse.
---
--- Each test covers a claim in docs/design/rendering.md; `prova attest` holds every claim to a proof
--- that ran, and `prova specs backfill` holds every proof here to a claim. The paths are BUILT from
--- the spec's identity, never spelled by hand, so a renamed project moves them with it.
---
--- The BEHAVIORAL bar (the platform env contract, health, metrics, structured logs, CI parity)
--- lives in proofs/standards.prova.lua. Nothing here builds or boots, so it needs no docker.

local p6m = require("p6m")

local DOC = "docs/design/rendering.md#"

-- Two name shapes: casing bugs only show on the multi-word one.
for _, project in ipairs({ "example-service", "user-details-service" }) do
  local s = p6m.spec{
    language = "java", shape = "basic",
    project = project, solution = "acme-platform", registry = "ghcr.io/acme",
    answers = { group_id = "acme.platform", artifactory_host = "acme.jfrog.io" },
  }
  local p = s.project_dir
  local pkg = "acme/platform/" .. string.lower((string.gsub(s.project_dir, "[^%w]", "")))
  local server = p .. "-server/src/main/java/" .. pkg .. "/server/"
  archetect.verify(p6m.render(s), {
    name = s.label .. ":render",
    project_dir = s.project_dir,
    expected_files = {
      "pom.xml",
      "README.md",
      p .. "-bom/pom.xml",
      p .. "-core/pom.xml",
      p .. "-server/pom.xml",
      p .. "-integration-tests/pom.xml",
      server .. "Application.java",
      server .. "RootController.java",
      p .. "-server/src/main/resources/application.yaml",
      p .. "-core/src/main/java/" .. pkg .. "/core/CoreConfig.java",
      ".github/workflows/build.yaml",
      ".platform/docker/local/Dockerfile",
      ".platform/docker/prd/Dockerfile",
    },
    -- A basic service has no domain: no entity scaffold, no persistence, no resource code.
    absent_files = {
      p .. "-persistence/pom.xml",
      p .. "-api/pom.xml",
      p .. "-server/src/main/resources/db/changelog/db.changelog-master.yaml",
      p .. "-core/src/main/java/" .. pkg .. "/core/domain",
    },
    yaml_globs = { ".platform/kubernetes/**/*.yaml", ".github/workflows/*.yaml" },
    covers = {
      layout = DOC .. "bootable-layout",
      fully_rendered = DOC .. "fully-rendered",
      yaml = DOC .. "manifests-parse",
    },
  })
end
