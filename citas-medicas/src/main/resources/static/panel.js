'use strict';

const el = (tag, text, className) => {
  const node = document.createElement(tag);
  if (text != null) node.textContent = text;
  if (className) node.className = className;
  return node;
};

const contenido = document.querySelector('#contenido');
const editor = document.querySelector('#editor');
const formulario = document.querySelector('#formulario');
const guardar = document.querySelector('#guardar');
const errorFormulario = document.querySelector('#form-error');
const anuncio = document.querySelector('#anuncio');
const api = '/api/proyecto';

const estados = {
  activo: ['ACTIVO', 'INACTIVO'],
  pago: ['PENDIENTE', 'PAGADO', 'RECHAZADO'],
  notificacion: ['PENDIENTE', 'ENVIADA', 'FALLIDA']
};
const opciones = {
  DIA_SEMANA: ['LUNES', 'MARTES', 'MIERCOLES', 'JUEVES', 'VIERNES', 'SABADO', 'DOMINGO'],
  METODO_PAGO: ['EFECTIVO', 'TARJETA', 'TRANSFERENCIA', 'SINPE']
};
const tablas = {
  CITA: ['Citas', 'ID_PACIENTE ID_MEDICO ID_ESPECIALIDAD FECHA_CITA HORA_CITA MOTIVO', 'FECHA_CITA HORA_CITA MOTIVO'],
  PACIENTE: ['Pacientes', 'ID_USUARIO IDENTIFICACION NOMBRE APELLIDO1 APELLIDO2? TELEFONO? FECHA_NACIMIENTO? DIRECCION? ESTADO'],
  MEDICO: ['Médicos', 'IDENTIFICACION NOMBRE APELLIDO1 APELLIDO2? TELEFONO? CORREO ESTADO'],
  ESPECIALIDAD: ['Especialidades', 'NOMBRE DESCRIPCION? ESTADO'],
  HORARIO: ['Horarios', 'ID_MEDICO DIA_SEMANA HORA_INICIO HORA_FIN ESTADO'],
  MEDICO_ESPECIALIDAD: ['Médicos y especialidades', 'ID_MEDICO ID_ESPECIALIDAD'],
  HISTORIAL_CITA: ['Historial de citas', 'ID_CITA ACCION DESCRIPCION?', 'ACCION DESCRIPCION?'],
  NOTIFICACION: ['Notificaciones', 'ID_CITA MENSAJE FECHA_ENVIO ESTADO'],
  PAGO: ['Pagos', 'ID_CITA MONTO METODO_PAGO', 'MONTO METODO_PAGO'],
  USUARIO: ['Usuarios', 'CORREO CONTRASENA ESTADO ID_ROL', 'CORREO CONTRASENA? ESTADO ID_ROL'],
  ROL: ['Roles', 'NOMBRE DESCRIPCION? ESTADO']
};
const etiquetas = {
  ID_CITA:'ID de cita', ID_USUARIO:'ID de usuario', ID_MEDICO:'ID de médico',
  ID_PACIENTE:'ID de paciente', ID_ROL:'ID de rol', ID_ESPECIALIDAD:'ID de especialidad',
  ID_HORARIO:'ID de horario', ID_HISTORIAL:'ID de historial', ID_PAGO:'ID de pago', ID_NOTIFICACION:'ID de notificación',
  IDENTIFICACION:'Identificación', TELEFONO:'Teléfono', DIRECCION:'Dirección', CONTRASENA:'Contraseña',
  DESCRIPCION:'Descripción', ACCION:'Acción', DIA_SEMANA:'Día de la semana',
  APELLIDO1:'Primer apellido', APELLIDO2:'Segundo apellido', METODO_PAGO:'Método de pago',
  ADMITE_NULOS:'Admite nulos'
};
const titulo = campo => etiquetas[campo] || campo.toLowerCase().replaceAll('_', ' ').replace(/^./, c => c.toUpperCase());

async function pedir(url, method = 'GET', data) {
  const headers = {Accept: 'application/json'};
  if (method !== 'GET') {
    const csrf = await pedir(api + '/csrf');
    headers[csrf.cabecera] = csrf.token;
    headers['Content-Type'] = 'application/json';
  }
  const response = await fetch(url, {method, headers, body: data == null ? undefined : JSON.stringify(data)});
  const respuesta = await response.json().catch(() => ({}));
  if (!response.ok) throw new Error(respuesta.error || respuesta.detalle || 'La operación no se completó.');
  return respuesta;
}

function boton(texto, accion, estilo) {
  const b = el('button', texto, estilo);
  b.type = 'button';
  b.addEventListener('click', accion);
  return b;
}

function encabezado(parent, texto, detalle, accion) {
  const h = el('div', null, 'heading');
  const grupo = el('div');
  grupo.append(el('h1', texto));
  if (detalle) grupo.append(el('span', detalle, 'muted'));
  h.append(grupo);
  if (accion) h.append(accion);
  parent.append(h);
}

function tablaHTML(columnas, filas, acciones) {
  if (!filas.length) return el('p', 'No hay registros para mostrar.', 'muted');
  const caja = el('div', null, 'table-wrap');
  const tabla = el('table');
  const encabezados = tabla.createTHead().insertRow();
  for (const campo of columnas) encabezados.append(el('th', titulo(campo)));
  if (acciones) encabezados.append(el('th', 'Acciones'));
  const cuerpo = tabla.createTBody();
  for (const fila of filas) {
    const row = cuerpo.insertRow();
    for (const campo of columnas) {
      const celda = row.insertCell();
      const valor = fila[campo];
      celda.append(el('span', valor == null ? '—' : String(valor).replace(
        /^(\d{4}-\d{2}-\d{2})T(\d{2}:\d{2})(?::\d{2}(?:\.\d+)?)?$/, '$1 $2'),
        campo === 'ESTADO' ? 'pill' : undefined));
    }
    if (acciones) row.insertCell().append(acciones(fila));
  }
  caja.append(tabla);
  return caja;
}

async function conexion() {
  const barra = document.querySelector('#conexion');
  try {
    const respuesta = await pedir('/api/conexion');
    barra.textContent = 'Oracle conectado';
    barra.className = 'connection ok';
    return respuesta;
  } catch (error) {
    barra.textContent = 'Oracle sin conexión';
    barra.className = 'connection fail';
    throw error;
  }
}

function pruebaEn(panel, ejecuta, salida) {
  return async () => {
    panel.classList.remove('error');
    panel.textContent = 'Consultando…';
    try { panel.textContent = salida(await ejecuta()); }
    catch (error) { panel.textContent = error.message; panel.classList.add('error'); }
  };
}

function inicio(vista) {
  const hero = el('section', null, 'hero');
  hero.append(el('h1', 'Sistema de Citas Médicas'),
    el('p', 'Gestiona citas, pacientes y servicios del consultorio desde el panel conectado a Oracle.'));
  const enlace = el('a', 'Abrir citas', 'button primary');
  enlace.href = '#CITA';
  hero.append(enlace);
  vista.append(hero);
  const tarjetas = el('div', null, 'cards');
  for (const [nombre, texto, url] of [
    ['Gestión clínica', 'Consulta las citas y su historial, registra pagos y revisa horarios.', '#CITA'],
    ['Administración', 'Gestiona usuarios activos y sus roles.', '#USUARIO'],
    ['Diccionario de datos', 'Revisa las columnas, las llaves y las restricciones del esquema.', '#diccionario']
  ]) {
    const card = el('section', null, 'card');
    const link = el('a', 'Abrir sección');
    link.href = url;
    card.append(el('h2', nombre), el('p', texto, 'muted'), link);
    tarjetas.append(card);
  }
  const verificar = el('section', null, 'card');
  const resultado = el('pre', 'Selecciona una prueba.');
  const acciones = el('div', null, 'actions');
  acciones.append(boton('Probar conexión', pruebaEn(resultado, conexion,
    r => 'Conexión exitosa · ' + r.usuario)),
    boton('Probar integración', pruebaEn(resultado, () => pedir('/api/integracion'),
      r => r.estado + ' · ' + r.tablasConsultadas + ' de 11 tablas consultadas')));
  verificar.append(el('h2', 'Conexión e integración'), acciones, resultado);
  tarjetas.append(verificar);
  vista.append(tarjetas);
}

async function registros(vista, nombre, pagina = 0, mensaje = '') {
  const [etiqueta, alta, edicion = alta] = tablas[nombre];
  vista.replaceChildren();
  encabezado(vista, etiqueta, nombre, boton('Nuevo registro',
    () => abrirEditor(nombre, alta, null, {}, mensaje => registros(vista, nombre, pagina, mensaje)), 'primary'));
  if (mensaje) vista.append(el('p', mensaje, 'muted'));
  const panel = el('section', null, 'panel');
  panel.append(el('p', 'Cargando registros…'));
  vista.append(panel);
  try {
    const data = await pedir(api + '/registros/' + nombre + '?pagina=' + pagina);
    if (!panel.isConnected) return;
    if (!data.filas.length && pagina > 0) return registros(vista, nombre, pagina - 1, mensaje);
    const recargar = mensaje => registros(vista, nombre, pagina, mensaje);
    const acciones = fila => {
      const grupo = el('div', null, 'actions');
      const claves = Object.fromEntries(data.claves.map(c => [c, String(fila[c])]));
      grupo.append(boton('Editar', () => abrirEditor(nombre, edicion, fila, claves, recargar)));
      if (nombre === 'CITA' && ['PENDIENTE', 'CONFIRMADA'].includes(fila.ESTADO)) {
        grupo.append(boton('Cancelar cita', () => confirmar(
          'Cancelar cita', 'Se registrará la cancelación en el historial.', '/citas/cancelar', claves, recargar)),
          boton('Estado', () => abrirEditor(nombre, 'ESTADO', fila, claves, recargar,
            {ruta: '/citas/estado', valores: ['CONFIRMADA', 'FINALIZADA']})));
      }
      if (nombre === 'PAGO') {
        grupo.append(boton('Estado', () => abrirEditor(nombre, 'ESTADO', fila, claves, recargar,
          {ruta: '/pagos/estado', valores: estados.pago})));
      }
      grupo.append(boton('Eliminar', () => confirmar('Eliminar registro',
        'Si tiene dependencias o su estado impide eliminarlo, Oracle mostrará el motivo.',
        '/registros/' + nombre + '/eliminar', claves, recargar), 'danger'));
      return grupo;
    };
    panel.replaceChildren(tablaHTML(data.columnas, data.filas, acciones));
    if (pagina > 0 || data.hayMas) {
      const pager = el('div', null, 'pager');
      const anterior = boton('Anterior', () => registros(vista, nombre, pagina - 1));
      const siguiente = boton('Siguiente', () => registros(vista, nombre, pagina + 1));
      anterior.disabled = pagina === 0;
      siguiente.disabled = !data.hayMas;
      pager.append(anterior, el('span', 'Página ' + (pagina + 1)), siguiente);
      panel.append(pager);
    }
  } catch (error) {
    panel.replaceChildren(el('p', error.message, 'error'), boton('Reintentar', () => registros(vista, nombre, pagina)));
  }
}

function control(campo, valor, requerido, valores) {
  const label = el('label', titulo(campo) + (requerido ? ' *' : ''));
  const input = valores ? el('select') : el(['DESCRIPCION','MENSAJE','MOTIVO','DIRECCION'].includes(campo) ? 'textarea' : 'input');
  input.name = campo;
  input.required = requerido;
  if (valores) {
    for (const v of valores) input.add(new Option(v, v));
  } else if (input.tagName === 'INPUT') {
    if (campo.startsWith('ID_') || campo === 'MONTO') {
      input.type = 'number'; input.min = campo === 'MONTO' ? '0.01' : '1';
      input.step = campo === 'MONTO' ? '0.01' : '1';
    } else if (campo.startsWith('HORA_')) input.type = 'time';
    else if (campo === 'FECHA_ENVIO') input.type = 'datetime-local';
    else if (campo.startsWith('FECHA_')) input.type = 'date';
    else if (campo === 'CORREO') input.type = 'email';
    else if (campo === 'CONTRASENA') {
      input.type = 'password'; input.autocomplete = 'new-password'; input.minLength = 8;
      if (!requerido) input.placeholder = 'Dejar vacía para conservar';
    }
  }
  if (valor != null && campo !== 'CONTRASENA') {
    input.value = input.type === 'date' ? String(valor).slice(0, 10)
      : input.type === 'datetime-local' ? String(valor).slice(0, 16) : valor;
  }
  label.append(input);
  return label;
}

function mostrarEditor(tituloModal, elementos, accion, textoBoton = 'Guardar') {
  document.querySelector('#editor-titulo').textContent = tituloModal;
  document.querySelector('#campos').replaceChildren(...elementos);
  errorFormulario.textContent = '';
  guardar.textContent = textoBoton;
  guardar.disabled = false;
  formulario.onsubmit = async event => {
    event.preventDefault();
    const datos = Object.fromEntries(new FormData(formulario));
    guardar.disabled = true;
    errorFormulario.textContent = '';
    try {
      await accion(datos);
      editor.close();
    } catch (error) { errorFormulario.textContent = error.message; }
    finally { guardar.disabled = false; }
  };
  editor.showModal();
}

function abrirEditor(nombre, campos, fila, claves, recargar, estado) {
  const items = campos.split(' ').map(c => {
    const campo = c.replace('?', '');
    const valores = campo === 'ESTADO'
      ? estado?.valores || (nombre === 'NOTIFICACION' ? estados.notificacion : estados.activo)
      : opciones[campo];
    return control(campo, fila?.[campo], !c.endsWith('?'), valores);
  });
  const ruta = estado?.ruta || '/registros/' + nombre;
  mostrarEditor(estado ? 'Cambiar estado' : fila ? 'Editar registro' : 'Nuevo registro', items, async datos => {
    const r = await pedir(api + ruta, fila && !estado ? 'PUT' : 'POST', {claves, datos});
    anuncio.textContent = r.mensaje;
    recargar(r.mensaje);
  });
}

function confirmar(tituloModal, texto, ruta, claves, recargar) {
  mostrarEditor(tituloModal, [el('p', texto)], async () => {
    const r = await pedir(api + ruta, 'POST', {claves});
    anuncio.textContent = r.mensaje;
    recargar(r.mensaje);
  }, 'Confirmar');
}

function diccionario(vista) {
  encabezado(vista, 'Diccionario de datos', 'Columnas y restricciones consultadas en Oracle');
  const panel = el('section', null, 'panel');
  const etiqueta = el('label', 'Tabla');
  const selector = el('select');
  for (const nombre of Object.keys(tablas)) selector.add(new Option(nombre, nombre));
  etiqueta.append(selector);
  const barra = el('div', null, 'inline');
  barra.append(etiqueta);
  const salida = el('div');
  panel.append(barra, salida);
  vista.append(panel);
  let version = 0;
  async function cargar() {
    const actual = ++version;
    salida.replaceChildren(el('p', 'Consultando…'));
    try {
      const r = await pedir(api + '/diccionario/' + selector.value);
      if (actual !== version) return;
      salida.replaceChildren(el('h2', 'Columnas'), tablaHTML(['COLUMNA','TIPO','ADMITE_NULOS'], r.columnas),
        el('h2', 'Llaves y restricciones'), tablaHTML(['NOMBRE','TIPO','COLUMNA','REFERENCIA','CONDICION','ESTADO'],
          r.restricciones.map(f => ({...f, TIPO: ({P:'Primaria', R:'Foránea', U:'Única', C:'Check / nulo'})[f.TIPO] || f.TIPO}))));
    } catch (error) {
      if (actual === version) salida.replaceChildren(el('p', error.message, 'error'));
    }
  }
  selector.addEventListener('change', cargar);
  cargar();
}

async function objetos(vista) {
  encabezado(vista, 'Objetos PL/SQL', 'Inventario del esquema y consultas de demostración');
  const ejemplos = el('section', null, 'panel');
  ejemplos.append(el('h2', 'Probar una función o un cursor'));
  const barra = el('div', null, 'inline');
  const id = control('ID_ESPECIALIDAD', '1', true);
  id.firstChild.textContent = 'Identificador';
  const campo = id.querySelector('input');
  const salida = el('pre', 'Selecciona una consulta.');
  const funcion = (ruta, texto) => boton(texto, pruebaEn(salida,
    () => pedir('/api/' + ruta + '/' + encodeURIComponent(campo.value) + '/total-citas'),
    r => 'Total de citas: ' + r.resultado));
  barra.append(id, funcion('pacientes', 'Citas por paciente'), funcion('medicos', 'Citas por médico'),
    boton('Cursor de especialidad', pruebaEn(salida,
      () => pedir(api + '/cursores/' + encodeURIComponent(campo.value)),
      r => r.filas.length ? JSON.stringify(r.filas[0], null, 2) : 'No se encontró la especialidad.')));
  ejemplos.append(barra, salida);
  const inventario = el('section', null, 'panel');
  inventario.append(el('p', 'Cargando objetos…'));
  vista.append(ejemplos, inventario);
  try {
    const r = await pedir(api + '/objetos');
    const selector = el('select');
    selector.add(new Option('Todos los tipos', ''));
    for (const tipo of new Set(r.objetos.map(o => o.TIPO))) selector.add(new Option(tipo, tipo));
    const filtro = el('label', 'Tipo de objeto');
    filtro.append(selector);
    const barra = el('div', null, 'inline');
    barra.append(filtro);
    const lista = el('div');
    const filtrar = () => lista.replaceChildren(tablaHTML(['TIPO','NOMBRE','ESTADO'],
      r.objetos.filter(o => !selector.value || o.TIPO === selector.value)));
    selector.addEventListener('change', filtrar);
    inventario.replaceChildren(el('h2', 'Inventario de Oracle'), barra, lista);
    filtrar();
  } catch (error) { inventario.replaceChildren(el('p', error.message, 'error')); }
}

function navegar() {
  const hash = location.hash.slice(1);
  const ruta = Object.hasOwn(tablas, hash) || ['diccionario','plsql'].includes(hash) ? hash : 'inicio';
  document.querySelectorAll('nav a').forEach(link => {
    if (link.hash === '#' + ruta) link.setAttribute('aria-current', 'page');
    else link.removeAttribute('aria-current');
  });
  const vista = el('div');
  contenido.replaceChildren(vista);
  if (ruta === 'inicio') inicio(vista);
  else if (ruta === 'diccionario') diccionario(vista);
  else if (ruta === 'plsql') objetos(vista);
  else registros(vista, ruta);
}

document.querySelector('#cerrar-editor').onclick = () => editor.close();
document.querySelector('#cancelar-editor').onclick = () => editor.close();
window.addEventListener('hashchange', navegar);
navegar();
conexion().catch(() => {});
