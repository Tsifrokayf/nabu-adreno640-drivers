# Xiaomi Pad 5 (`nabu`) — Adreno 640 Hybrid GPU Drivers (GLES v819.0.2 + Mesa Turnip V32 Vulkan 1.4)

Универсальный гибридный модуль GPU-драйверов для **Xiaomi Pad 5 (`nabu`, Snapdragon 860 / SM8150-AC, Adreno 640)** под **все прошивки** (MIUI 13/14, HyperOS 1/2/3, LineageOS, PixelOS, crDroid, Evolution X, ArrowOS, Paranoid Android — **Android 11–16**), совместим с **KernelSU, Magisk и APatch**.

> Готовый бинарный ZIP-архив (~61 МБ) прикреплён в разделе **Releases** (бинарные `.so` не хранятся в Git-истории).
>
> Связанные независимые репозитории для `nabu`:
> - Оптимизация железа, разгон GPU 692 МГц и 120 Гц: [nabu-hardware-oc-optimizer](https://github.com/Tsifrokayf/nabu-hardware-oc-optimizer)
> - Hi-Res звук (32-bit/384 кГц, 256-tap FIR, LDAC 990 kbps): [nabu-hires-audio](https://github.com/Tsifrokayf/nabu-hires-audio)

## Что внутри

| API / Компонент | Сток (`nabu`) | С модулем (`v2.1`) |
| --- | --- | --- |
| **OpenGL ES 3.2** | `V@0502` / `V@0530` | **Qualcomm Adreno `V@0819.0.2 (08/04/25)`**, компилятор `E031.50.02.00` (32 + 64 bit) |
| **OpenCL** | 2.0 | **OpenCL 3.0** (`libCB.so`, `libOpenCL_adreno.so`, `libadreno_compiler_cl.so`) |
| **Vulkan (64-bit)** | `1.1.128` (~81 расширение) | **Mesa Turnip V32** (`Mesa 26.3.0-devel`, `Turnip Adreno 640`) — **Vulkan `1.3.363` device / `1.4.0` instance, 194 расширения** |
| **Vulkan Feature XML** | `1.1` | `android.hardware.vulkan.version-1_3.xml` (`4206592`) + `1_4.xml` (`4210688`) |

## Универсальная совместимость со всеми ОС на `nabu`

1. **Автоопределение `libdmabufheap.so`:** на прошивках с VNDK 30–32 (MIUI 13/14, HyperOS 1/2/3) используется комплектная библиотека `libdmabufheap.so`, а на более новых AOSP / LineageOS (VNDK 33+), где она уже есть в `/vendor/lib*`, `customize.sh` автоматически сохраняет нативную библиотеку прошивки.
2. **Сохранён стоковый `libC2D2.so` (32 + 64 bit):** в `v819.0.2` убрана поддержка `gpu_id=5` (Adreno 640) в `libC2D2.so` — сохранение стокового `libC2D2.so` полностью исключает ошибки `Adreno-C2D` и проблемы с рендерингом UI/камеры на любых прошивках.
3. **Сохранён стоковый `libadreno_app_profiles.so`:** исключён из оверлея, т.к. версия из v819 требует отсутствующий на SM8150 `vendor.qti.qspmhal@1.0.so`.
4. **Блюр и прозрачность в MIUI / HyperOS 1–3:** модуль **не** отключает `zygote_preload_graphics` (`ro.zygote.disable_gl_preload`), поэтому шейдеры размытия (`MiBlurBlendUtils`) в шторке, папках и виджетах работают без артефактов.
5. **Чистый SELinux + очистка кэша шейдеров:** `customize.sh` выставляет точные контексты (`same_process_hal_file`, `vendor_hal_file`, `vendor_configs_file`, `vendor_file`) и очищает устаревшие shader-кэши во всех разделах.

## Установка

1. Скачай `nabu-adreno640-v819-turnip-v32-v2.1.zip` из раздела **Releases**.
2. Установи через **KernelSU**, **Magisk** или **APatch**.
3. Перезагрузи планшет (первый запуск может быть на 5–10 секунд дольше из-за пересборки шейдерного кэша).

## Проверка после установки

```bash
adb shell dumpsys SurfaceFlinger | grep -E "GLES|Vulkan"
adb shell pm list features | grep vulkan
```

## Откат
Удали или отключи модуль `adreno640_v819_nabu` в KernelSU / Magisk / APatch и перезагрузи планшет.
