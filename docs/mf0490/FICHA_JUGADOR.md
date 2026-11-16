# REWIND 1999 — ficha para jugadores / player guide

## Español

Un videoclub ficticio ha recuperado su catálogo de cintas. La web y los servicios antiguos guardan varias huellas. Puedes seguir la trastienda, escuchar las ondas, visitar el almacén o investigar la hemeroteca. Una ruta basta para llegar a las dos banderas; también puedes cruzar caminos.

**Objetivo:** encuentra `user.txt` con una cuenta limitada de Ubuntu y `root.txt` después de investigar los permisos del sistema. Explica qué pistas te llevaron a cada etapa. La trastienda es el inicio recomendado; la hemeroteca requiere más investigación. No necesitas Internet ni credenciales administrativas.

### Datos para jugar

| Elemento | Dato |
|---|---|
| Máquina | La IP que reciba la VM |
| Nombre de la web | `videoclub.rewind.test` |
| Idioma | Español en `/`; el selector ES/EN está en cada página |
| Servicios | Descúbrelos por enumeración |
| Certificado | Emitido por una CA de laboratorio |
| Banderas | `user.txt` y `root.txt` |

Si tu equipo no resuelve el nombre de la web, añade a su archivo `hosts` la IP de la VM seguida de `videoclub.rewind.test`. Espera a que WordPress termine de iniciar después del arranque.

### Aviso del certificado en la AttackBox

El HTTPS del videoclub utiliza un certificado firmado por nuestra CA de laboratorio. Firefox de la AttackBox puede mostrar «Warning: Potential Security Risk Ahead» o «Not Secure» porque todavía no conoce esa CA. Comprueba que la dirección es exactamente `https://videoclub.rewind.test` y que estás dentro de la Room asignada. Para esta práctica puedes abrir **Advanced** y continuar al sitio; esa aceptación solo corresponde a este laboratorio. Otra opción es instalar el certificado **público** de la CA en el navegador. No hace falta ninguna clave privada para jugar.

La web tiene portada, catálogo y archivo. El catálogo presenta películas ficticias; el archivo reúne las cuatro rutas. Las normas aparecen en todas las páginas.

Realiza pruebas solo contra la máquina asignada. No borres ni alteres sus registros.

## English

A fictional video store has reopened its tape catalogue. Its website and old services hold clues in the backroom, the airwaves, the stockroom and the archive. One route is enough to reach both flags, and you can switch paths along the way.

**Goal:** find `user.txt` through a limited Ubuntu account, then investigate local permissions to find `root.txt`. Explain the clues you followed. The backroom is the recommended start; the archive needs more investigation. You do not need Internet access or administrator credentials.

### Playing details

| Item | Detail |
|---|---|
| Machine | The VM's assigned IP address |
| Website name | `videoclub.rewind.test` |
| Language | English at `/?pagename=english`; ES/EN switch on every page |
| Services | Discover them through enumeration |
| Certificate | Issued by a lab CA |
| Flags | `user.txt` and `root.txt` |

If your computer cannot resolve the website name, add the VM's IP address followed by `videoclub.rewind.test` to its `hosts` file. Give WordPress a moment to start after boot.

### Certificate warning in the AttackBox

The video store uses an HTTPS certificate signed by our lab CA. AttackBox Firefox may show “Warning: Potential Security Risk Ahead” or “Not Secure” because it does not yet trust that CA. Check that the address is exactly `https://videoclub.rewind.test` and that you are in the assigned Room. For this lab, you can open **Advanced** and continue to the site; this exception applies only to this lab. You can also import the CA's **public** certificate into the browser. No private key is needed to play.

The website has a home page, a film catalogue and an archive. The archive presents all four routes. The rules appear on every page.

Test only the assigned machine. Do not delete or alter its logs.
