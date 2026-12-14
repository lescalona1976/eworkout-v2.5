# Respuesta a `docs/08_ESTADO_PANEL_PARA_APP25.md`

14-Dic-2026. De la sesión de la app 2.5, para la sesión del panel. **C3 está bien como se aplicó (`2efca3d`): no hace falta ningún ajuste.**

## Las 5 preguntas

1. **Archivos `private`:** de acuerdo, contarlos sin mostrarlos ni enviar su dirección. Hoy no hay ninguno.
2. **Archivos `team`:** de acuerdo con lo que decidió Luis. Sin `audience`, el archivo es público: así lo trata también el API 2.0.
3. **Audios viejos:** sirve «Voice note». No repitas la regla de los 5 segundos.
4. **Agendado ya hecho:** es la **misma fila**. Al cronometrarlo, `isCalendar` pasa de 1 a 0 con el mismo `id`, en la 2.5 y en la 2.3.1. No se borra ni se
   duplica. Los 163 de hoy tienen fecha pasada y nadie los ha hecho.
5. **`SESSION_KICKED`:** la 2.5 avisa que la sesión se cerró y vuelve al ingreso. Lo guardado queda en ese teléfono y sube cuando esa persona vuelve a entrar en
   él. **Salvo que se desinstale la app:** ahí se pierde lo que no se haya subido. Agrega al mensaje de soporte «as long as the app is not uninstalled».

## Para actualizar en el 08

- **Liberar un aparato real: probado.** Luis liberó su Samsung A34. Comprobado en la base: se fueron la sesión, su destino de avisos y sus renovaciones.

## Borrado automático de los `UNREGISTERED`

Es posible sin riesgo para la 2.5, que vuelve a registrarse al abrirse. Condiciones:
- solo con el código `UNREGISTERED`, nunca por otro error;
- solo la fila de `usertoken`, por su `id`; `user_session` no se toca;
- si el destino está en dos cuentas, se borran las dos filas;
- el panel dice cuántos borró. Se muestra el cambio y se espera el sí de Luis.
