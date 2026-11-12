# REWIND 1999 — ficha para jugadores / player guide

## Español

Un videoclub ficticio ha recuperado su catálogo de cintas. La web y los servicios antiguos guardan varias huellas. Puedes seguir la trastienda, escuchar las ondas, visitar el almacén o investigar la hemeroteca. Una ruta basta para llegar a las dos banderas; también puedes cruzar caminos.

**Objetivo:** encuentra `user.txt` con una cuenta limitada de Ubuntu y `root.txt` después de investigar los permisos del sistema. Explica qué pistas te llevaron a cada etapa. La trastienda es el inicio recomendado; la hemeroteca requiere más investigación. No necesitas Internet ni credenciales administrativas.

## English

A fictional video store has reopened its tape catalogue. Its website and old services hold clues in the backroom, the airwaves, the stockroom and the archive. One route is enough to reach both flags, and you can switch paths along the way.

**Goal:** find `user.txt` through a limited Ubuntu account, then investigate local permissions to find `root.txt`. Explain the clues you followed. The backroom is the recommended start; the archive needs more investigation. You do not need Internet access or administrator credentials.

## Datos para jugar / Playing details

| Elemento / Item | Dato / Detail |
|---|---|
| Máquina / Machine | La IP que reciba la VM / The VM's assigned IP address |
| Nombre web / Website name | `videoclub.rewind.test` |
| Idiomas / Languages | Español en `/` · English at `/?pagename=english`; selector ES/EN en cada página / ES/EN switch on every page |
| Servicios / Services | Descúbrelos por enumeración / Discover them through enumeration |
| Certificado / Certificate | Emitido por una CA de laboratorio / Issued by a lab CA |
| Banderas / Flags | `user.txt` y `root.txt` |

**ES:** Si tu equipo no resuelve el nombre de la web, añade a su archivo `hosts` la IP de la VM seguida de `videoclub.rewind.test`. Espera a que WordPress termine de iniciar después del arranque.

**ES:** La web tiene portada, catálogo y archivo. El catálogo presenta películas ficticias; el archivo reúne las cuatro rutas. Las normas aparecen en todas las páginas.

**EN:** If your computer cannot resolve the website name, add the VM's IP address followed by `videoclub.rewind.test` to its `hosts` file. Give WordPress a moment to start after boot.

**EN:** The website has a home page, a film catalogue and an archive. The archive presents all four routes. The rules appear on every page.

**ES:** Realiza pruebas solo contra la máquina asignada y conserva los registros para el análisis posterior.

**EN:** Test only the assigned machine and keep its logs for the later investigation.
