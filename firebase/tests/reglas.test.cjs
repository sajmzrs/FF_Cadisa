const { readFileSync } = require('node:fs');
const { resolve } = require('node:path');
const { test, before, after } = require('node:test');
const { initializeTestEnvironment, assertSucceeds, assertFails } = require('@firebase/rules-unit-testing');
const { doc, setDoc, getDoc, updateDoc, deleteDoc, getDocs, collection, deleteField, Timestamp, query, where, serverTimestamp, writeBatch, GeoPoint } = require('firebase/firestore');

const { ref, uploadBytes, getBytes } = require('firebase/storage');

let entorno;
const perfil = (uid, rol = 'cliente') => ({ uid, rol, email: `${uid}@example.test`, display_name: 'Prueba', created_time: Timestamp.now() });
const db = (uid) => entorno.authenticatedContext(uid).firestore();
const ahora = Date.now();
const enDias = (dias) => Timestamp.fromMillis(ahora + dias * 86400000);
const crearSolicitud = (bd, id, cambios = {}) => setDoc(doc(bd, 'solicitudes', id), {
  codigo: `SOL-${id}`,
  userRef: doc(bd, 'users/cliente'),
  servicioRef: doc(bd, 'servicios/limpieza'),
  servicioId: 'limpieza',
  tipoInmueble: 'Residencial',
  areaCantidad: 12.5,
  direccion: 'San José, casa de prueba',
  fotos: [],
  cupoId: 'abierto',
  fechaPreferida: enDias(1),
  franja: 'manana',
  estado: 'En revisión',
  creadaEn: serverTimestamp(),
  ...cambios,
});
before(async () => {
  entorno = await initializeTestEnvironment({
    projectId: 'demo-cadisa-reglas',
    firestore: {host: '127.0.0.1', port: 8188, rules: readFileSync(resolve(__dirname, '../firestore.rules'), 'utf8')},
    storage: {host: '127.0.0.1', port: 9198, rules: readFileSync(resolve(__dirname, '../storage.rules'), 'utf8')},
  });
  await entorno.withSecurityRulesDisabled(async (contexto) => {
    const datosPrueba = contexto.firestore();
    for (const uid of ['cliente', 'otro', 'admin']) {
      await setDoc(doc(datosPrueba, 'users', uid), perfil(uid, uid === 'admin' ? 'admin' : 'cliente'));
    }
    await setDoc(doc(datosPrueba, 'servicios/limpieza'), { activo: true });
    await setDoc(doc(datosPrueba, 'servicios/inactivo'), { activo: false });
    for (const [id, dias, disponible] of [['abierto', 1, true], ['cerrado', 2, false], ['pasado', -1, true], ['lejano', 15, true]]) {
      await setDoc(doc(datosPrueba, 'disponibilidad', id), { inicio: enDias(dias), franja: 'manana', disponible });
    }
  });
});
after(async () => { if (entorno) await entorno.cleanup(); });

test('registro: perfil básico de FlutterFlow y actualización posterior', async () => {
  const referencia = doc(db('nuevo'), 'users/nuevo');
  const datos = perfil('nuevo');
  delete datos.rol;
  await assertSucceeds(setDoc(referencia, datos));
  await assertSucceeds(updateDoc(referencia, {rol: 'cliente', tipo: 'fisica', cedula: '123', phone_number: '88881234'}));
});
test('registro: creación propia con rol cliente', () => assertSucceeds(setDoc(doc(db('empresa'), 'users/empresa'), {...perfil('empresa'), tipo: 'empresa'})));
test('registro: consulta del documento propio inexistente', () => assertSucceeds(getDoc(doc(db('inexistente'), 'users/inexistente'))));
test('bloquea crear perfil ajeno', () => assertFails(setDoc(doc(db('cliente'), 'users/ajeno'), perfil('ajeno'))));
test('bloquea crear un administrador desde el cliente', () => assertFails(setDoc(doc(db('intruso'), 'users/intruso'), perfil('intruso', 'admin'))));
test('bloquea UID distinto al documento', () => assertFails(setDoc(doc(db('nuevoUid'), 'users/nuevoUid'), perfil('otroUid'))));
test('bloquea campos no declarados al crear', () => assertFails(setDoc(doc(db('extra'), 'users/extra'), {...perfil('extra'), permisos: ['admin']})));
test('bloquea creación anónima', () => assertFails(setDoc(doc(entorno.unauthenticatedContext().firestore(), 'users/anonimo'), perfil('anonimo'))));
test('cliente puede leer su perfil', () => assertSucceeds(getDoc(doc(db('cliente'), 'users/cliente'))));
test('cliente no puede leer otro perfil', () => assertFails(getDoc(doc(db('cliente'), 'users/otro'))));
test('anónimo no puede leer perfiles', () => assertFails(getDoc(doc(entorno.unauthenticatedContext().firestore(), 'users/cliente'))));
test('cliente no puede listar usuarios', () => assertFails(getDocs(collection(db('cliente'), 'users'))));
test('administrador puede leer perfiles', () => assertSucceeds(getDoc(doc(db('admin'), 'users/cliente'))));
test('administrador puede listar perfiles', () => assertSucceeds(getDocs(collection(db('admin'), 'users'))));
test('cliente puede actualizar datos de contacto', () => assertSucceeds(updateDoc(doc(db('cliente'), 'users/cliente'), {display_name: 'Nombre editado', phone_number: '88880000'})));
test('cliente no puede elevar su rol', () => assertFails(updateDoc(doc(db('cliente'), 'users/cliente'), {rol: 'admin'})));
test('cliente no puede cambiar su UID', () => assertFails(updateDoc(doc(db('cliente'), 'users/cliente'), {uid: 'otro'})));
test('cliente no puede cambiar la fecha de creación', () => assertFails(updateDoc(doc(db('cliente'), 'users/cliente'), {created_time: Timestamp.fromMillis(0)})));
test('cliente no puede escribir en otro perfil', () => assertFails(updateDoc(doc(db('cliente'), 'users/otro'), {display_name: 'Alterado'})));
test('administrador no puede editar perfiles ajenos desde la app', () => assertFails(updateDoc(doc(db('admin'), 'users/cliente'), {rol: 'admin'})));
test('administrador no puede quitar su rol desde la app', () => assertFails(updateDoc(doc(db('admin'), 'users/admin'), {rol: deleteField()})));
test('bloquea tipos de datos incorrectos', () => assertFails(updateDoc(doc(db('cliente'), 'users/cliente'), {phone_number: 88880000})));
test('bloquea borrar el perfil propio', () => assertFails(deleteDoc(doc(db('cliente'), 'users/cliente'))));
test('bloquea borrar perfiles ajenos como admin', () => assertFails(deleteDoc(doc(db('admin'), 'users/otro'))));
test('bloquea colecciones todavía no autorizadas', () => assertFails(setDoc(doc(db('cliente'), 'calificaciones/prueba'), {userRef: 'cliente'})));

test('catálogo solo lista servicios activos y autenticados', async () => {
  const servicios = collection(db('cliente'), 'servicios');
  await assertSucceeds(getDocs(query(servicios, where('activo', '==', true))));
  await assertFails(getDocs(servicios));
  await assertFails(getDoc(doc(entorno.unauthenticatedContext().firestore(), 'servicios/limpieza')));
});

test('cliente consulta disponibilidad pero no la modifica', async () => {
  const cupo = doc(db('cliente'), 'disponibilidad/abierto');
  await assertSucceeds(getDoc(cupo));
  await assertFails(updateDoc(cupo, { disponible: false }));
});

test('cliente guarda su solicitud, consulta su historial y no puede duplicar el código', async () => {
  const bd = db('cliente');
  const id = 'solicitud00000000001';
  const referencia = doc(bd, 'solicitudes', id);
  await assertSucceeds(crearSolicitud(bd, id));
  await assertSucceeds(getDoc(referencia));
  await assertSucceeds(getDocs(query(collection(bd, 'solicitudes'), where('userRef', '==', doc(bd, 'users/cliente')))));
  await assertFails(crearSolicitud(bd, id));
  await assertFails(updateDoc(referencia, { estado: 'Confirmada' }));
  await assertFails(getDoc(doc(db('otro'), 'solicitudes', id)));
  await assertSucceeds(getDocs(collection(db('admin'), 'solicitudes')));
});

test('impide crear solicitudes ajenas, cotizadas o con servicio inactivo', async () => {
  const bd = db('cliente');
  const id = 'solicitud00000000002';
  await assertFails(crearSolicitud(bd, id, { userRef: doc(bd, 'users/otro') }));
  await assertFails(crearSolicitud(bd, id, { estado: 'Confirmada' }));
  await assertFails(crearSolicitud(bd, id, { total: 11300 }));
  await assertFails(crearSolicitud(bd, id, { servicioRef: doc(bd, 'servicios/inactivo'), servicioId: 'inactivo' }));
  await assertFails(crearSolicitud(bd, id, { servicioRef: doc(bd, 'servicios/inactivo') }));
});

test('impide guardar una preferencia cerrada, pasada, fuera del rango o distinta al cupo', async () => {
  const bd = db('cliente');
  const id = 'solicitud00000000003';
  await assertFails(crearSolicitud(bd, id, { cupoId: 'cerrado', fechaPreferida: enDias(2) }));
  await assertFails(crearSolicitud(bd, id, { cupoId: 'pasado', fechaPreferida: enDias(-1) }));
  await assertFails(crearSolicitud(bd, id, { cupoId: 'lejano', fechaPreferida: enDias(15) }));
  await assertFails(crearSolicitud(bd, id, { franja: 'tarde' }));
  await assertFails(crearSolicitud(bd, id, { fechaPreferida: enDias(2) }));
});

test('impide guardar un formulario incompleto o un código distinto al documento', async () => {
  const bd = db('cliente');
  const id = 'solicitud00000000004';
  await assertFails(crearSolicitud(bd, id, { areaCantidad: 0 }));
  await assertFails(crearSolicitud(bd, id, { direccion: '   ' }));
  await assertFails(crearSolicitud(bd, id, { codigo: 'SOL-1047' }));
  await assertFails(crearSolicitud(bd, id, { creadaEn: enDias(-1) }));
});

const cotizacion = (cambios = {}) => ({
  estado: 'Cotización lista',
  montoSinIva: 50,
  iva: 7,
  total: 57,
  notaAdmin: '',
  cotizadaEn: serverTimestamp(),
  venceEn: enDias(7),
  ...cambios,
});

test('solo un administrador puede cotizar con IVA correcto y conservar los datos del cliente', async () => {
  const cliente = db('cliente');
  const id = 'solicitud00000000005';
  const ruta = `solicitudes/${id}`;
  const admin = doc(db('admin'), ruta);
  await assertSucceeds(crearSolicitud(cliente, id));
  await assertFails(updateDoc(doc(cliente, ruta), cotizacion()));
  await assertFails(updateDoc(admin, cotizacion({ iva: 6, total: 56 })));
  await assertFails(updateDoc(admin, cotizacion({ total: 58 })));
  await assertFails(updateDoc(admin, cotizacion({ venceEn: enDias(-1) })));
  await assertFails(updateDoc(admin, cotizacion({ direccion: 'Otra dirección' })));
  await assertSucceeds(updateDoc(admin, cotizacion()));
  await assertFails(updateDoc(admin, cotizacion({ notaAdmin: 'Cambiar después' })));
  await assertSucceeds(getDoc(doc(cliente, ruta)));
});

test('solo el dueño acepta una cotización vigente sin alterar su precio', async () => {
  const cliente = db('cliente');
  const id = 'solicitud00000000006';
  const ruta = `solicitudes/${id}`;
  const referencia = doc(cliente, ruta);
  const acepta = { estado: 'Confirmada', respondidaEn: serverTimestamp() };
  await assertSucceeds(crearSolicitud(cliente, id));
  await assertFails(updateDoc(referencia, acepta));
  await assertSucceeds(updateDoc(doc(db('admin'), ruta), cotizacion()));
  await assertFails(updateDoc(doc(db('otro'), ruta), acepta));
  await assertFails(updateDoc(referencia, { ...acepta, total: 1 }));
  await assertSucceeds(updateDoc(referencia, acepta));
  await assertFails(updateDoc(referencia, { ...acepta, estado: 'Cancelada' }));
});

test('permite rechazar con motivo y bloquea responder una cotización vencida', async () => {
  const cliente = db('cliente');
  const id = 'solicitud00000000007';
  const ruta = `solicitudes/${id}`;
  const rechaza = { estado: 'Cancelada', motivoRechazo: 'Cambio de planes', respondidaEn: serverTimestamp() };
  await assertSucceeds(crearSolicitud(cliente, id));
  await assertSucceeds(updateDoc(doc(db('admin'), ruta), cotizacion()));
  await assertSucceeds(updateDoc(doc(cliente, ruta), rechaza));
  const vencida = 'solicitudes/solicitud00000000008';
  await entorno.withSecurityRulesDisabled(async (contexto) => {
    const bd = contexto.firestore();
    await setDoc(doc(bd, vencida), { ...cotizacion({ venceEn: enDias(-1) }), userRef: doc(bd, 'users/cliente') });
  });
  await assertFails(updateDoc(doc(cliente, vencida), rechaza));
});

const fechaCuadrilla = Timestamp.fromDate(new Date('2027-03-01T14:00:00Z'));
const fechaAlterna = Timestamp.fromDate(new Date('2027-03-01T15:00:00Z'));
const diaCuadrilla = Date.parse('2027-03-01T00:00:00Z');
const datosEquipo = { nombre: 'Cuadrilla Norte', encargado: 'J. Mora', tecnicos: 3, placa: 'DEMO-01', activa: true };

async function prepararCuadrillas(id) {
  await entorno.withSecurityRulesDisabled(async (contexto) => {
    const bd = contexto.firestore();
    const lote = writeBatch(bd);
    lote.set(doc(bd, 'cuadrillas', id), datosEquipo);
    lote.set(doc(bd, 'cuadrillas', id + '-inactiva'), {...datosEquipo, activa: false});
    for (const [sufijo, estado, fecha, franja] of [
      ['uno', 'Confirmada', fechaCuadrilla, 'manana'],
      ['dos', 'Confirmada', fechaAlterna, 'manana'],
      ['tres', 'Confirmada', fechaCuadrilla, 'tarde'],
      ['revision', 'En revisión', fechaCuadrilla, 'manana'],
    ]) {
      lote.set(doc(bd, 'solicitudes', id + '-' + sufijo), {
        estado, fechaPreferida: fecha, franja, cupoId: 'cupo-' + sufijo,
        userRef: doc(bd, 'users/cliente'), total: 50850,
      });
    }
    await lote.commit();
  });
}

const asignacion = (id, cambios = {}) => ({
  cuadrillaId: id,
  cuadrillaNombre: datosEquipo.nombre,
  cuadrillaEncargado: datosEquipo.encargado,
  cuadrillaTecnicos: datosEquipo.tecnicos,
  cuadrillaPlaca: datosEquipo.placa,
  asignadaEn: serverTimestamp(),
  ...cambios,
});

function reservar(bd, equipo, idSolicitud, franja = 'manana', cambios = {}) {
  const lote = writeBatch(bd);
  lote.set(doc(bd, 'cuadrillas', equipo, 'reservas', `${diaCuadrilla}-${franja}`),
    {solicitudId: idSolicitud});
  lote.update(doc(bd, 'solicitudes', idSolicitud), asignacion(equipo, cambios));
  return lote.commit();
}

test('asignación: admin reserva y el dueño lee el equipo de su solicitud', async () => {
  const id = 'cuadrilla-ver';
  await prepararCuadrillas(id);
  const admin = db('admin');
  const cliente = db('cliente');
  await assertSucceeds(getDocs(query(collection(admin, 'cuadrillas'), where('activa', '==', true))));
  await assertFails(getDoc(doc(cliente, 'cuadrillas', id)));
  await assertFails(getDoc(doc(cliente, 'cuadrillas', id, 'reservas', `${diaCuadrilla}-manana`)));
  await assertSucceeds(reservar(admin, id, id + '-uno'));
  const propia = await assertSucceeds(getDoc(doc(cliente, 'solicitudes', id + '-uno')));
  require('node:assert/strict').equal(propia.data().cuadrillaNombre, datosEquipo.nombre);
  await assertFails(getDoc(doc(db('otro'), 'solicitudes', id + '-uno')));
});

test('asignación: bloquea operación unilateral, rol indebido, equipo inactivo, hora incorrecta y cambios ajenos', async () => {
  const id = 'cuadrilla-permisos';
  await prepararCuadrillas(id);
  const admin = db('admin');
  const idSolicitud = id + '-uno';
  await assertFails(updateDoc(doc(admin, 'solicitudes', idSolicitud), asignacion(id)));
  await assertFails(setDoc(doc(admin, 'cuadrillas', id, 'reservas', `${diaCuadrilla}-manana`),
    {solicitudId: idSolicitud}));
  await assertFails(reservar(db('cliente'), id, idSolicitud));
  await assertFails(reservar(admin, id + '-inactiva', idSolicitud));
  await assertFails(reservar(admin, id, id + '-revision'));
  await assertFails(reservar(admin, id, idSolicitud, 'tarde'));
  await assertFails(reservar(admin, id, idSolicitud, 'manana', {cuadrillaNombre: 'Alterada'}));
  await assertFails(reservar(admin, id, idSolicitud, 'manana', {total: 1}));
  await assertSucceeds(reservar(admin, id, idSolicitud));
});

test('asignación: solo una reserva concurrente por equipo, día y franja', async () => {
  const id = 'cuadrilla-concurrencia';
  await prepararCuadrillas(id);
  const admin = db('admin');
  const intentos = await Promise.allSettled([
    reservar(admin, id, id + '-uno'),
    reservar(admin, id, id + '-dos'),
  ]);
  require('node:assert/strict').equal(intentos.filter((resultado) => resultado.status === 'fulfilled').length, 1);
  await assertSucceeds(reservar(admin, id, id + '-tres', 'tarde'));
});

const diaFuera = enDias(3);
const diaNuevo = enDias(4);
const turnoViejo = Date.parse(new Date(diaFuera.toMillis()-21600000).toISOString().slice(0,10)+'T00:00:00Z')+'-manana';
const sinEquipo = Object.fromEntries(['cuadrillaId','cuadrillaNombre','cuadrillaEncargado',
  'cuadrillaTecnicos','cuadrillaPlaca','asignadaEn'].map((campo) => [campo, deleteField()]));

async function prepararGestion(id, {fecha = diaFuera, estado = 'Confirmada', equipo = false} = {}) {
  await entorno.withSecurityRulesDisabled(async (contexto) => {
    const bd = contexto.firestore();
    const lote = writeBatch(bd);
    lote.set(doc(bd,'disponibilidad/hu10-abierto'), {inicio: diaNuevo, franja:'tarde', disponible:true});
    lote.set(doc(bd,'disponibilidad/hu10-cerrado'), {inicio: diaNuevo, franja:'tarde', disponible:false});
    lote.set(doc(bd,'solicitudes',id), {
      userRef:doc(bd,'users/cliente'), estado, fechaPreferida:fecha,
      franja:'manana', cupoId:'abierto', total:50850,
      ...(equipo ? {cuadrillaId:id, cuadrillaNombre:'Sur', asignadaEn:Timestamp.now()} : {}),
    });
    if (equipo) lote.set(doc(bd,'cuadrillas',id,'reservas',turnoViejo), {solicitudId:id});
    await lote.commit();
  });
}

const cancelacion = () => ({estado:'Cancelada',gestionadaEn:serverTimestamp()});
const cambioFecha = (cupoId='hu10-abierto') => ({fechaPreferida:diaNuevo,franja:'tarde',cupoId,gestionadaEn:serverTimestamp()});

function gestionarConReserva(bd,id,cambios) {
  const lote = writeBatch(bd);
  lote.delete(doc(bd,'cuadrillas',id,'reservas',turnoViejo));
  lote.update(doc(bd,'solicitudes',id), {...sinEquipo,...cambios});
  return lote.commit();
}

test('citas: reprogramar a un turno abierto conserva la cotización y libera la reserva', async () => {
  const id = 'hu10-reprogramar';
  await prepararGestion(id,{equipo:true});
  const cliente = db('cliente');
  const cita = doc(cliente,'solicitudes',id);
  await assertFails(updateDoc(cita,{...sinEquipo,...cambioFecha()}));
  await assertFails(gestionarConReserva(cliente,id,cambioFecha('hu10-cerrado')));
  await assertFails(gestionarConReserva(cliente,id,{...cambioFecha(),total:1}));
  await assertSucceeds(gestionarConReserva(cliente,id,cambioFecha()));
  const datos = (await getDoc(cita)).data();
  const a = require('node:assert/strict');
  a.equal(datos.estado,'Confirmada'); a.equal(datos.total,50850);
  a.equal(datos.cupoId,'hu10-abierto'); a.equal(datos.cuadrillaId,undefined);
  a.equal((await getDoc(doc(db('admin'),'cuadrillas',id,'reservas',turnoViejo))).exists(),false);
});

test('citas: solo el dueño cancela y la reserva solo se borra junto con la cita', async () => {
  const id = 'hu10-cancelar';
  await prepararGestion(id,{equipo:true});
  const cliente = db('cliente');
  await assertFails(gestionarConReserva(db('otro'),id,cancelacion()));
  await assertFails(deleteDoc(doc(cliente,'cuadrillas',id,'reservas',turnoViejo)));
  await assertFails(updateDoc(doc(cliente,'solicitudes',id),cancelacion()));
  await assertSucceeds(gestionarConReserva(cliente,id,cancelacion()));
  await assertFails(updateDoc(doc(cliente,'solicitudes',id),cambioFecha()));
});

test('citas: se requiere estado confirmado y al menos 24 horas antes de la cita', async () => {
  const cliente = db('cliente');
  for (const [id,datos] of [
    ['hu10-menos-24',{fecha:Timestamp.fromMillis(Date.now()+23*3600000)}],
    ['hu10-sin-confirmar',{estado:'Cotización lista'}]
  ]) {
    await prepararGestion(id,datos);
    await assertFails(updateDoc(doc(cliente,'solicitudes',id),cancelacion()));
    await assertFails(updateDoc(doc(cliente,'solicitudes',id),cambioFecha()));
  }
  await prepararGestion('hu10-sin-equipo');
  await assertSucceeds(updateDoc(doc(cliente,'solicitudes/hu10-sin-equipo'),cancelacion()));
});

const finalizacion = () => ({estado: 'Finalizada', finalizadaEn: serverTimestamp()});
const opinion = (id, cambios = {}) => ({
  solicitudId: id, estrellas: 4, aspectos: ['Puntualidad', 'Calidad'],
  comentario: 'Buen servicio', creadaEn: serverTimestamp(), ...cambios,
});

test('finalización: solo admin puede cerrar una cita atendida con cuadrilla', async () => {
  const id = 'hu13-finalizacion';
  await prepararGestion(id, {fecha: enDias(-1), equipo: true});
  await prepararGestion('hu13-futura', {equipo: true});
  await prepararGestion('hu13-sin-equipo', {fecha: enDias(-1)});
  const admin = db('admin');
  const cita = doc(admin, 'solicitudes', id);
  await assertFails(updateDoc(doc(db('cliente'), 'solicitudes', id), finalizacion()));
  await assertFails(updateDoc(doc(admin, 'solicitudes/hu13-futura'), finalizacion()));
  await assertFails(updateDoc(doc(admin, 'solicitudes/hu13-sin-equipo'), finalizacion()));
  await assertFails(updateDoc(cita, {...finalizacion(), total: 1}));
  await assertSucceeds(updateDoc(cita, finalizacion()));
  await assertFails(updateDoc(cita, finalizacion()));
  require('node:assert/strict').equal((await getDoc(cita)).data().total, 50850);
});

test('calificación: solo el cliente dueño puede crear una por solicitud finalizada', async () => {
  const id = 'hu13-opinion';
  await prepararGestion(id, {estado: 'Finalizada', fecha: enDias(-1)});
  await prepararGestion('hu13-confirmada');
  const cliente = db('cliente');
  const propia = doc(cliente, 'calificaciones', id);
  await assertSucceeds(getDoc(propia));
  await assertFails(setDoc(doc(cliente, 'calificaciones/hu13-confirmada'), opinion('hu13-confirmada')));
  await assertFails(setDoc(doc(db('otro'), 'calificaciones', id), opinion(id)));
  await assertFails(setDoc(doc(db('admin'), 'calificaciones', id), opinion(id)));
  await assertSucceeds(setDoc(propia, opinion(id, {aspectos: [], comentario: ''})));
  await assertFails(setDoc(propia, opinion(id)));
  await assertFails(deleteDoc(propia));
  await assertSucceeds(getDoc(propia));
  await assertSucceeds(getDocs(collection(db('admin'), 'calificaciones')));
  await assertFails(getDoc(doc(db('otro'), 'calificaciones', id)));
  await assertFails(getDocs(collection(cliente, 'calificaciones')));
});

test('calificación: valida estrellas, aspectos, comentario y vínculo antes de guardar', async () => {
  const id = 'hu13-valores';
  await prepararGestion(id, {estado: 'Finalizada', fecha: enDias(-1)});
  const referencia = doc(db('cliente'), 'calificaciones', id);
  for (const cambio of [
    {estrellas: 0}, {estrellas: 6}, {estrellas: 3.5},
    {aspectos: ['Calidad', 'Calidad']}, {aspectos: ['Otro']},
    {comentario: 'x'.repeat(501)}, {solicitudId: 'otra-cita'},
  ]) {
    await assertFails(setDoc(referencia, opinion(id, cambio)));
  }
  await assertSucceeds(setDoc(referencia, opinion(id, {estrellas: 5})));
});

const direccionCasa = 'CasaHu11Demo00000001';
const direccionOficina = 'OficHu11Demo00000001';
const datosDireccion = (cambios = {}) => ({
  nombre: 'Casa demo', provincia: 'San José', canton: 'Curridabat',
  senas: 'Dirección ficticia', creadaEn: serverTimestamp(), ...cambios,
});

test('direcciones: crea una libreta privada y cambia a una principal propia', async () => {
  const cliente = db('cliente');
  const libreta = doc(cliente, 'direcciones/cliente');
  const rutaCasa = 'direcciones/cliente/entradas/' + direccionCasa;
  const rutaOficina = 'direcciones/cliente/entradas/' + direccionOficina;
  await assertSucceeds(getDoc(libreta));
  await assertFails(setDoc(libreta, {principalId: direccionCasa}));
  const lote = writeBatch(cliente);
  lote.set(doc(cliente, rutaCasa), datosDireccion());
  lote.set(libreta, {principalId: direccionCasa});
  await assertSucceeds(lote.commit());
  await assertSucceeds(setDoc(doc(cliente, rutaOficina), datosDireccion({nombre: 'Oficina demo'})));
  await assertSucceeds(setDoc(libreta, {principalId: direccionOficina}));
  const principal = (await getDoc(libreta)).data();
  require('node:assert/strict').equal(principal.principalId, direccionOficina);
  await assertSucceeds(getDocs(collection(cliente, 'direcciones/cliente/entradas')));
  for (const uid of ['otro', 'admin']) {
    const bd = db(uid);
    await assertFails(getDoc(doc(bd, rutaCasa)));
    await assertFails(getDocs(collection(bd, 'direcciones/cliente/entradas')));
    await assertFails(setDoc(doc(bd, 'direcciones/cliente'), {principalId: direccionCasa}));
  }
});

test('direcciones: acepta punto geográfico y exige datos completos en entrada manual', async () => {
  const cliente = db('otro');
  const ref = doc(cliente, 'direcciones/otro/entradas', direccionCasa);
  await assertFails(setDoc(ref, datosDireccion({senas: ''})));
  await assertFails(setDoc(ref, datosDireccion({nombre: '   '})));
  await assertFails(setDoc(ref, datosDireccion({ubicacion: '9.93,-84.08'})));
  await assertSucceeds(setDoc(ref, datosDireccion({
    provincia: '', canton: '', senas: '', ubicacion: new GeoPoint(9.93, -84.08),
  })));
  await assertFails(setDoc(doc(db('cliente'), 'direcciones/cliente'), {principalId: 'NoExiste000000000001'}));
});

test('adjuntos: acepta únicamente una lista de identificadores únicos de la solicitud', async () => {
  await assertSucceeds(crearSolicitud(db('cliente'), 'adjuntosReglas000001', {fotos: ['1', '2', '3'], fotosPropietario: 'cliente'}));
  await assertFails(crearSolicitud(db('cliente'), 'adjuntosReglas000002', {fotos: ['1', '1'], fotosPropietario: 'cliente'}));
  await assertFails(crearSolicitud(db('cliente'), 'adjuntosReglas000003', {fotos: ['https://example.test/foto.png'], fotosPropietario: 'cliente'}));
  await assertFails(crearSolicitud(db('cliente'), 'adjuntosReglas000004', {fotos: [1], fotosPropietario: 'cliente'}));
  await assertFails(crearSolicitud(db('cliente'), 'adjuntosReglas000005', {fotos: ['1'], fotosPropietario: 'otro'}));
});

test('adjuntos: propietario carga, administrador lee solo fotos de la solicitud guardada', async () => {
  const id = 'adjuntosStorage00001';
  const ruta = `solicitudes_fotos/cliente/${id}`;
  const objeto = (uid, archivo) => ref(entorno.authenticatedContext(uid).storage(), `${ruta}/${archivo}`);
  const subir = (objeto, bytes = new Uint8Array([137, 80, 78, 71]), contentType = 'image/png') =>
    uploadBytes(objeto, bytes, {contentType});
  await assertSucceeds(subir(objeto('cliente', '1')));
  await assertSucceeds(subir(objeto('cliente', '2')));
  await assertFails(subir(objeto('otro', '3')));
  await assertFails(subir(objeto('cliente', '6')));
  await assertFails(subir(objeto('cliente', '3'), new Uint8Array([1]), 'text/plain'));
  await assertFails(subir(objeto('cliente', '3'), new Uint8Array(5 * 1024 * 1024 + 1)));
  await assertFails(getBytes(objeto('admin', '1')));
  await assertSucceeds(crearSolicitud(db('cliente'), id, {fotos: ['1'], fotosPropietario: 'cliente'}));
  await assertSucceeds(getBytes(objeto('cliente', '1')));
  await assertSucceeds(getBytes(objeto('admin', '1')));
  await assertFails(getBytes(objeto('admin', '2')));
  await assertFails(getBytes(objeto('otro', '1')));
  await assertFails(getBytes(ref(entorno.unauthenticatedContext().storage(), `${ruta}/1`)));
  await assertFails(subir(objeto('cliente', '1')));
  const solicitudAdmin = doc(db('admin'), 'solicitudes', id);
  const solicitudCliente = doc(db('cliente'), 'solicitudes', id);
  await assertFails(updateDoc(solicitudAdmin, cotizacion({fotos: ['2']})));
  await assertFails(updateDoc(solicitudAdmin, cotizacion({fotosPropietario: 'otro'})));
  await assertSucceeds(updateDoc(solicitudAdmin, cotizacion()));
  const acepta = {estado: 'Confirmada', respondidaEn: serverTimestamp()};
  await assertFails(updateDoc(solicitudCliente, {...acepta, fotos: []}));
  await assertSucceeds(updateDoc(solicitudCliente, acepta));
  const confirmada = (await getDoc(solicitudCliente)).data();
  require('node:assert/strict').deepEqual(confirmada.fotos, ['1']);
  require('node:assert/strict').equal(confirmada.fotosPropietario, 'cliente');
  const foto = await getBytes(objeto('admin', '1'));
  require('node:assert/strict').deepEqual([...new Uint8Array(foto)], [137, 80, 78, 71]);
});


test('adjuntos: las fotos siguen siendo opcionales al solicitar un servicio', async () => {
  const id = 'sinFotosCotiz0000001';
  const cliente = db('cliente');
  const solicitud = doc(cliente, 'solicitudes', id);
  await assertFails(crearSolicitud(cliente, id, {fotos: [], fotosPropietario: 'cliente'}));
  await assertSucceeds(crearSolicitud(cliente, id));
  const datos = (await getDoc(solicitud)).data();
  require('node:assert/strict').deepEqual(datos.fotos, []);
  require('node:assert/strict').equal('fotosPropietario' in datos, false);
  await assertSucceeds(updateDoc(doc(db('admin'), 'solicitudes', id), cotizacion()));
});


const fichaCatalogo = {
  titulo: 'Limpieza de sillones demo',
  descripcion: 'Limpieza de tapicería.\nSecado al terminar.',
  categoria: 'Limpieza profunda',
  precioBase: 13500,
  unidad: 'visita',
  duracion: '2 horas',
  entornos: ['Residencial', 'Comercial'],
  inclusiones: [],
  activo: true,
};

test('catálogo: administrador crea, edita, desactiva y reactiva la misma ficha', async () => {
  const ruta = 'servicios/demo-hu17';
  const admin = doc(db('admin'), ruta);
  const cliente = db('cliente');
  const ficha = doc(cliente, ruta);
  const activos = query(collection(cliente, 'servicios'), where('activo', '==', true));

  await assertSucceeds(getDoc(admin));
  await assertSucceeds(setDoc(admin, fichaCatalogo));
  await assertSucceeds(updateDoc(admin, {precioBase: 16000, duracion: '3 horas'}));
  require('node:assert/strict').equal((await getDoc(ficha)).get('precioBase'), 16000);

  await assertSucceeds(updateDoc(admin, {activo: false}));
  await assertFails(getDoc(ficha));
  const listado = await assertSucceeds(getDocs(activos));
  require('node:assert/strict').equal(listado.docs.some((d) => d.id === admin.id), false);
  require('node:assert/strict').equal((await getDoc(admin)).get('activo'), false);

  await assertSucceeds(updateDoc(admin, {activo: true}));
  require('node:assert/strict').equal((await getDoc(ficha)).get('duracion'), '3 horas');
  await assertFails(deleteDoc(admin));
});

test('catálogo: clientes no escriben y la regla valida campos y fichas anteriores', async () => {
  const admin = db('admin');
  const nueva = doc(admin, 'servicios/demo-hu17-invalido');
  await assertFails(setDoc(doc(db('cliente'), nueva.path), fichaCatalogo));
  await assertFails(setDoc(nueva, {...fichaCatalogo, descripcion: '  '}));
  await assertFails(setDoc(nueva, {...fichaCatalogo, precioBase: 0}));
  await assertFails(setDoc(nueva, {...fichaCatalogo, entornos: ['Residencial', 'Residencial']}));
  await assertFails(setDoc(nueva, {...fichaCatalogo, categoria: 'Categoría inexistente'}));

  const anterior = doc(admin, 'servicios/inactivo');
  await assertSucceeds(getDocs(collection(admin, 'servicios')));
  await assertFails(updateDoc(doc(db('cliente'), anterior.path), {activo: true}));
  await assertFails(updateDoc(anterior, {activo: 'true'}));
  await assertSucceeds(updateDoc(anterior, {activo: true}));
  await assertSucceeds(updateDoc(anterior, {activo: false}));
});

test('avisos: el cliente registra y consulta sus propias lecturas', async () => {
  const bd = db('cliente');
  const solicitudId = 'avisosSolicitud00001';
  await assertSucceeds(crearSolicitud(bd, solicitudId));
  const lectura = doc(bd, 'notificaciones', 'cliente_' + solicitudId + '_cotizacion');
  const datos = {
    usuarioId: 'cliente',
    solicitudId,
    evento: 'cotizacion',
    leidaEn: serverTimestamp(),
  };
  await assertSucceeds(setDoc(lectura, datos));
  await assertSucceeds(setDoc(lectura, datos));
  const propias = query(collection(bd, 'notificaciones'), where('usuarioId', '==', 'cliente'));
  const resultado = await assertSucceeds(getDocs(propias));
  require('node:assert/strict').equal(resultado.docs[0].id, lectura.id);
  await assertFails(getDocs(collection(bd, 'notificaciones')));
  await assertFails(getDoc(doc(db('otro'), lectura.path)));
  await assertFails(deleteDoc(lectura));
});

test('avisos: bloquea lecturas ajenas, documentos duplicados y eventos inválidos', async () => {
  const bd = db('cliente');
  const solicitudId = 'avisosSolicitud00002';
  await assertSucceeds(crearSolicitud(bd, solicitudId));
  const datos = {
    usuarioId: 'cliente',
    solicitudId,
    evento: 'confirmacion',
    leidaEn: serverTimestamp(),
  };
  await assertFails(setDoc(doc(bd, 'notificaciones', 'duplicado'), datos));
  await assertFails(setDoc(doc(db('otro'), 'notificaciones', 'otro_' + solicitudId + '_confirmacion'), {
    ...datos, usuarioId: 'otro',
  }));
  await assertFails(setDoc(doc(bd, 'notificaciones', 'cliente_' + solicitudId + '_otro'), {
    ...datos, evento: 'otro',
  }));
});
