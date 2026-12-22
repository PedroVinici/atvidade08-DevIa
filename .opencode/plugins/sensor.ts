import { resolve } from "node:path"
import { spawnSync } from "node:child_process"
import { appendFileSync } from "node:fs"

export const Sensor = async ({ directory }) => ({
  "tool.execute.before": async ({ tool }, { args }) => {
    const target = resolve(directory, "src/index.js")
    if (["read", "edit", "write"].includes(tool) &&
        resolve(directory, args.filePath || ".") === target) return
    if (tool !== "bash" || !/^git commit(?: |$)/.test(args.command) ||
        resolve(directory, args.workdir || ".") !== directory) {
      throw Error("Permitidos apenas read/edit/write em src/index.js e bash exato git commit --dry-run -a. Commit real reservado ao aluno.")
    }
    const check = spawnSync("./sensor", [], { cwd: directory, encoding: "utf8", timeout: 30000 })
    const result = check.stdout + check.stderr + (check.error?.message || "")
    appendFileSync(resolve(directory, ".git/ciclo.txt"), new Date().toISOString() + " status=" + check.status + "\n" + result)
    if (check.status !== 0) throw Error(result || "Sensor indisponível. Esperado status 0.")
    if (args.command !== "git commit --dry-run -a")
      throw Error("Sensor aprovado. Commit real reservado ao aluno. Use somente git commit --dry-run -a.")
  }
})
