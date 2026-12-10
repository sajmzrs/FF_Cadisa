# Reglas de Firestore y Storage

La copia de referencia es `firestore.rules`. Al sincronizar una exportación de
FlutterFlow, conserva este archivo: las reglas generadas por FlutterFlow no
incluyen las validaciones de roles y campos de esta versión.

El registro crea un perfil para el UID autenticado con el rol de cliente por
defecto. El dueño puede actualizar sus datos de perfil. El rol de administrador
se asigna fuera de la app con acceso administrativo a Firebase. Los
administradores pueden consultar perfiles. La app no puede eliminar perfiles.

Para verificar las reglas en un emulador local con Node.js y Java:

```sh
cd firebase/tests
npm ci
npm test
```

Las pruebas usan Firestore y Storage Emulator en el proyecto local `demo-cadisa-reglas`. Para publicar las reglas, confirma primero el alcance de la revisión que se va a desplegar.

```sh
firebase deploy --only firestore:rules --project cadisa-f0rzvq
```

## Catálogo, solicitud y Agenda

- `servicios`: el catálogo consulta con `activo == true`. Envía la referencia del documento al detalle y al formulario.
- Formulario → Agenda: el formulario reemplaza `FFAppState().borradorAgenda` con `servicioRef`, `tipoInmueble` (`Residencial`, `Comercial` o `Industrial`), `areaCantidad`, `direccion` y `detalles`. El formulario y el selector conservan en memoria el borrador y los archivos. Agenda sube los adjuntos elegidos y guarda la solicitud al confirmar. Limpiar el borrador al enviar, iniciar otra solicitud o cerrar sesión.
- `disponibilidad`: un documento por fecha y franja, con `inicio` como timestamp de las 08:00 o 13:00 de Costa Rica, `franja` (`manana` o `tarde`) y `disponible` booleano. CADISA publica las franjas de lunes a sábado. Consultar las próximas dos semanas y bloquear cualquier día sin franjas disponibles.
- `solicitudes`: generar una referencia automática y mantenerla durante el intento de envío. Guardar `codigo` como `SOL-` seguido de ese ID, `userRef` de la sesión, `servicioId` derivado de `servicioRef.id`, `cupoId`, `fechaPreferida`, `franja`, los datos del borrador, estado `En revisión` y `creadaEn` del servidor. Mostrar la confirmación una vez completada la escritura. La preferencia no reserva una cuadrilla.
- Seguimiento consulta por `userRef` del cliente. Un administrador puede leer todas las solicitudes.
- Cotización: el administrador puede pasar de `En revisión` a `Cotización lista`. Se guardan `montoSinIva`, `iva` y `total` como colones enteros, `notaAdmin`, `cotizadaEn` y `venceEn`. La app usa siete días de vigencia y muestra el aviso al propietario a partir de `cotizadaEn`.
- Respuesta: el propietario de una cotización vigente puede pasar a `Confirmada` o `Cancelada`. Se guarda `respondidaEn` y un `motivoRechazo` opcional. Las reglas bloquean cambios al importe y a los datos originales.
- La demostración requiere al menos un servicio activo y franjas futuras de disponibilidad.

## Fotos opcionales (HU-06)

El selector conserva las fotos en memoria hasta que el cliente confirma en Agenda. Se admiten hasta cinco JPG o PNG de 5 MB cada uno. Agenda sube los archivos a `solicitudes_fotos/{uid}/{solicitudId}/{numero}` y guarda los números en `solicitudes.fotos`. Con adjuntos, también guarda `fotosPropietario`. Una solicitud sin adjuntos puede seguir el mismo flujo con una lista vacía.

Storage comprueba el UID de la ruta y, para la cuenta administradora, consulta el rol, el propietario y la referencia del archivo en Firestore antes de servirlo. La galería descarga con la sesión autenticada. El cliente puede volver a intentar el envío con el mismo código si pierde la respuesta.

Las reglas de cotización y aceptación impiden cambiar los números o el propietario de los adjuntos. Las pruebas locales comprueban esas transiciones, la lectura después de confirmar y el envío sin fotos. La puesta en producción requiere publicar las reglas de ambos servicios antes de activar la interfaz de adjuntos. Si el proveedor lo solicita, habilita el acceso del agente de servicio de Firebase Storage a Firestore para las reglas entre servicios.
