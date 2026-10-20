# Incidencias y comprobaciones durante PF89

| Problema u observación | Causa o hipótesis comprobada | Acción | Verificación |
|---|---|---|---|
| REWIND copiada no obtenía IP | Netplan seleccionaba la MAC de PF88, distinta de la MAC generada para PF89 | Guardar configuración y ajustar únicamente la coincidencia MAC en la copia | ens192 UP, 192.168.133.133 y conectividad; se conserva tras reinicio |
| Aviso de dirección en regla SYN443 | La regla no fijaba explícitamente el sentido del flujo | Añadir flow:to_server e incrementar rev a2 | suricata -T correcto sin el aviso y alerta real con SID1000002 rev2 |
| Docker rechazó una consulta ejecutada como rewind sin sudo | La cuenta no pertenece al grupo docker | Usar sudo en las órdenes Docker; no ampliar grupos ni permisos | Consulta administrativa y nginx -t correctos; ejemplos ajustados |
| /wp-json/wp/v2/posts devolvía404 | Ruta amigable no disponible con los enlaces existentes | Consultar ?rest_route=/wp/v2/posts sin cambiar enlaces permanentes | HTTP200 y datos WordPress recuperados |

Los errores de confianza sin CA y de nombre incorrecto son pruebas negativas previstas. El404 de /mf0489-correlacion-02 también es esperado: la ruta inexistente identifica la prueba y permite relacionar los registros.

No se borraron datos del videoclub ni se eliminaron volúmenes para resolver estos problemas. Se conservó PF88 y se trabajó en REWIND-PF89.
