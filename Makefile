# Análisis estático del proyecto (insumo para ADEVA DEV: adeva-tech-debt).
# No instala dependencias en los proyectos: npm audit viene con npm y ESLint se ejecuta con npx.

PROJECTS      := backend frontend mobile
REPORTS_DIR   := reports/static-analysis
ESLINT_CONFIG := tools/static-analysis/eslint.config.mjs
ESLINT_TARGETS := backend/src frontend/app.js mobile/App.js mobile/index.js
ESLINT_VERSION := 9

.DEFAULT_GOAL := help
.PHONY: help audit $(addprefix audit-,$(PROJECTS)) lint static-analysis summary clean-reports

help: ## Muestra esta ayuda
	@echo "Uso: make <objetivo>"
	@echo ""
	@grep -E '^[a-zA-Z_-]+:.*## ' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*## "}; {printf "  %-18s %s\n", $$1, $$2}'
	@printf "  %-18s %s\n" "audit-<proyecto>" "npm audit de un solo proyecto: $(addprefix audit-,$(PROJECTS))"
	@echo ""
	@echo "Reportes en $(REPORTS_DIR)/"

audit: $(addprefix audit-,$(PROJECTS)) ## npm audit en backend, frontend y mobile, y muestra el resumen
	@node tools/static-analysis/summary.js $(REPORTS_DIR)

# Regla de patrón estática: con .PHONY, GNU Make no aplica reglas de patrón implícitas.
$(addprefix audit-,$(PROJECTS)): audit-%:
	@mkdir -p $(REPORTS_DIR)
	@test -f $*/package-lock.json || { echo "$*: no tiene package-lock.json"; exit 1; }
	@echo "npm audit en $* ..."
	@cd $* && npm audit --json > ../$(REPORTS_DIR)/npm-audit-$*.json 2>/dev/null; \
		status=$$?; \
		if [ $$status -le 1 ]; then echo "  -> $(REPORTS_DIR)/npm-audit-$*.json"; \
		else echo "  npm audit falló en $* (código $$status)"; exit $$status; fi

lint: ## ESLint (calidad y complejidad) sobre backend, web y móvil
	@test -f $(ESLINT_CONFIG) || { echo "Falta $(ESLINT_CONFIG): no borres la carpeta tools/ (solo reports/)."; exit 1; }
	@mkdir -p $(REPORTS_DIR)
	@echo "ESLint en $(ESLINT_TARGETS) ..."
	@npx --yes eslint@$(ESLINT_VERSION) -c $(ESLINT_CONFIG) --format json -o $(REPORTS_DIR)/eslint.json $(ESLINT_TARGETS); \
		status=$$?; \
		if [ $$status -le 1 ]; then echo "  -> $(REPORTS_DIR)/eslint.json"; \
		else echo "  ESLint falló (código $$status)"; exit $$status; fi

static-analysis: $(addprefix audit-,$(PROJECTS)) lint ## audit + lint y resumen (todos los reportes)
	@node tools/static-analysis/summary.js $(REPORTS_DIR)

summary: ## Muestra el resumen de los reportes existentes
	@node tools/static-analysis/summary.js $(REPORTS_DIR)

clean-reports: ## Borra los reportes generados
	@rm -rf $(REPORTS_DIR)
	@echo "Reportes borrados: $(REPORTS_DIR)"
