# STAGED COMBO10 RELEASE — NO PUBLICAR TODAVÍA

Estado: **preparado / bloqueado hasta PASS físico**.

## Artefacto candidato

- Wrapper package: `com.nox4k.xuperfenix.testdirect`
- Wrapper versionCode: `6043001`
- Wrapper versionName: `6.4.30-combo10-player-dex-v123`
- Wrapper SHA-256: `a4288942445c91c1548a20d353c96bfe2ab947d8a68fe57ee5327b0b1c3f142b`
- Xuper interno package: `com.xuper.netxxus`
- Xuper versionCode: `43404`
- Xuper versionName: `4.34.4`
- Xuper APK SHA-256: `f3729203174541ad31b8130a750e9fea23b0143309dec5e639f2b17f27091122`
- Xuper `classes.dex` obligatorio: `fa624503a2c644ab38c00ee1a5eba7dcf7240a737251f3e67388d4ab7b3af92b`

## Distribución existente

Según la auditoría de servicios del proyecto:

- Downloader code: `8272460`
- endpoint público esperado: `https://nox-descargas.pagos-noxplay.workers.dev/fenix`
- el router viejo ya dispone del mecanismo `mandatoryUpdate:true` para versiones retiradas.

No cambiar el código Downloader. El cutover debe conservar esa ruta pública.

## Gate obligatorio antes del cutover

No publicar si falta cualquiera de estos puntos:

- [ ] instalación limpia de COMBO10 en teléfono real;
- [ ] COMBO10 instala/reconoce el Xuper interno correcto;
- [ ] `PLAYER_IDENTITY_OK=true` con `tools/verify_combo10_device.sh`;
- [ ] no aparece `Non-zero padding`;
- [ ] no aparece `VerifyError`;
- [ ] no aparece `ClassNotFoundException`;
- [ ] no aparece `FATAL EXCEPTION`;
- [ ] cerrar banner deja Home visible y usable;
- [ ] VPN privada funciona según ventana prevista;
- [ ] prueba Fire TV/Fire OS cuando sea posible.

## Secuencia de publicación una vez aprobado

1. congelar commit exacto aprobado;
2. recompilar release final desde el checkpoint reproducible;
3. verificar SHA-256 y firmas V1/V2/V3;
4. subir la APK aprobada al mecanismo de Release que alimenta `/fenix`;
5. comprobar que `/fenix` entrega exactamente el SHA aprobado;
6. conservar Downloader `8272460`;
7. activar/confirmar actualización obligatoria sólo cuando el binario servido esté verificado;
8. verificar una descarga real desde un dispositivo limpio;
9. observar errores y accesos después del corte.

## Rollback

Antes del cutover registrar:

- identificador/tag del release anterior;
- URL/asset anterior;
- SHA-256 anterior;
- procedimiento exacto para volver a apuntar `/fenix` al binario anterior.

Si tras publicar aparecen crashes de arranque o pérdida de Home, revertir inmediatamente el target de `/fenix` y luego desactivar la obligación si fuera necesario.

## Regla

**Esta rama es sólo staging. No mergear a `main`, no reemplazar Release y no tocar Worker hasta PASS físico.**
