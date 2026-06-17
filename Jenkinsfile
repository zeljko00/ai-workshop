/* groovylint-disable CompileStatic, LineLength */
// Minimal Jenkinsfile for ttcdev-awesome-copilot.
//
// This repo is a documentation / configuration hub — no build, no tests, no
// deploy. The pipeline exists only so the Bitbucket "merge requires green
// CI" rule has something to go green against.
//
// If we ever start shipping real artifacts from here (linted JSON schemas,
// a generated index, etc.), look at the platform repo's Jenkinsfile for
// inspiration (ttcdev shared library, docker python agent, uv-based ruff
// + pytest + integration stages).

@Library('ttcdev-jenkins-library') _

pipeline {
    agent {
        label 'ttcdev && linux'
    }

    environment {
        HOME = ttcdevSetHome()
    }

    stages {
        stage('Prepare environment') {
            steps {
                ttcdevEnvironment()
            }
        }

        stage('Sanity check') {
            steps {
                // Fail fast if someone breaks the MCP / opencode JSON drop-ins.
                sh '''
                    set -e
                    for f in \
                        copilot-template/.vscode/mcp.json \
                        copilot-template/copilot-cli.mcp-config.json \
                        opencode-template/opencode.json \
                        opencode-template/.opencode/themes/nord.json
                    do
                        echo "Validating $f"
                        # Strip // line comments before piping to a strict JSON parser
                        # (vscode.mcp.json is jsonc; the others are plain JSON but the
                        # strip is harmless).
                        sed -E 's://[^"\\n]*$::g' "$f" | python3 -c "import json,sys; json.load(sys.stdin)"
                    done
                '''
            }
        }
    }
}
