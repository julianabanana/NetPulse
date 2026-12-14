# Protección de la rama `main` (ruleset)

La guía del Prototipo Final (sección 3c) exige que `main` esté protegida con un
ruleset que obligue a pasar por un pull request y a que el check del workflow
esté en verde antes de integrar. Esto es **configuración del repositorio en
GitHub**, no código, y requiere permisos de administrador del repositorio.

## Pasos en GitHub

1. Repositorio → **Settings** → **Rules** → **Rulesets** → **New ruleset** →
   **New branch ruleset**.
2. **Ruleset Name:** `protect-main`.
3. **Enforcement status:** `Active`.
4. **Target branches** → **Add target** → **Include by pattern** → escribir
   `main`.
5. En **Rules**, activar:
   - **Require a pull request before merging**
     (deja el resto de opciones por defecto; con esto nadie puede hacer push
     directo a `main`).
   - **Require status checks to pass**
     → **Add checks** → buscar y seleccionar los checks del workflow de CI:
     - `Pruebas del backend`
     - `Construir imagen Docker (sin publicar)`
     (aparecen en la lista después de que el workflow se haya ejecutado al
     menos una vez; si no aparecen, abrir un PR de prueba para que corran.)
   - Marcar **Require branches to be up to date before merging**.
6. **Create**.

## Verificación (sirve para el video grupal, momento "Puerta de calidad")

1. Crear una rama desde `main`, romper una prueba a propósito y abrir un PR.
2. El check `Pruebas del backend` queda en rojo.
3. GitHub muestra el botón de merge bloqueado: "Required statuses must pass".
4. Al corregir la prueba y volver a verde, el merge se habilita.

## Nota

El token por defecto `GITHUB_TOKEN` de Actions respeta los rulesets. Los
administradores del repositorio pueden saltarse la protección solo si se
habilita "bypass"; para la entrega se recomienda **no** conceder bypass, para
que la puerta de calidad sea demostrable.
