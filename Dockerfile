# NetPulse (Odoo 17 / Python). Python es interpretado: no hay fase de
# compilacion como en Java, pero mantenemos dos etapas para separar la
# preparacion del codigo de la imagen final de ejecucion.

# Etapa 1: preparar el codigo del modulo (equivale a "construir").
FROM odoo:17.0 AS build
WORKDIR /build
# Copiamos solo lo necesario para la aplicacion.
COPY addons/ ./addons/
COPY config/odoo.conf ./odoo.conf
# Verificacion basica: compila los .py del modulo (falla si hay error de sintaxis).
USER root
RUN python3 -m compileall -q ./addons

# Etapa 2: imagen final de ejecucion, limpia y sin archivos de construccion.
FROM odoo:17.0
# El modulo vive en /mnt/extra-addons (ya esta en el addons_path por defecto).
COPY --from=build /build/addons/ /mnt/extra-addons/
COPY --from=build /build/odoo.conf /etc/odoo/odoo.conf
# Entrypoint que inicializa la base con datos de demostracion en el primer arranque.
COPY scripts/docker-entrypoint.sh /usr/local/bin/netpulse-entrypoint.sh
# netpulse_core se importa como paquete Python (from netpulse_core...);
# necesita estar en PYTHONPATH, igual que en compose.yaml.
ENV PYTHONPATH=/mnt/extra-addons
# La imagen base odoo:17.0 ya trae el usuario 'odoo' (no-root) y expone 8069.
USER root
RUN chmod +x /usr/local/bin/netpulse-entrypoint.sh
USER odoo
EXPOSE 8069
ENTRYPOINT ["/usr/local/bin/netpulse-entrypoint.sh"]
CMD ["-c", "/etc/odoo/odoo.conf"]
