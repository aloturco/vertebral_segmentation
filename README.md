# Dispositivo espinal y segmentación vertebral (E1, Biomecánica Computacional)

Flujo completo de modelado **específico de paciente** de la columna lumbar: desde una tomografía computarizada (CT) hasta el diseño de un dispositivo de fijación lumbar anterior para L4-L5, listo para análisis por elementos finitos.

**Autores:** Alejandro Loturco Acevedo · Rubén Darío Caro
**Institución:** Facultad de Ingeniería, Universidad de Antioquia, Medellín, Colombia
**Curso:** Biomecánica Computacional, semestre 2025-2 · agosto de 2026

![Ensamble del dispositivo en L4-L5](docs/img/09_ensamble_L4_L5.jpg)

---

## Flujo de trabajo

```
CT (.nii) ──► 3D Slicer ──► STL por vértebra ──► Meshmixer ──► Fusion 360 ──► Placa + tornillos
             segmentación   + estadísticas HU     reparación     sólidos,       sobre L4-L5
                            │                     remallado      cortical /
                            ▼                     offset         trabecular
                     HU → ρ_app → E
```

| Etapa | Herramienta | Resultado |
|---|---|---|
| 1. Segmentación | 3D Slicer (Crop Volume, Segment Editor: Threshold, Grow from Seeds, Joint Smoothing) | Segmentos L1-L5 y sacro exportados como STL |
| 2. Propiedades del material | Segment Statistics + Python | HU promedio → densidad aparente → módulo de Young |
| 3. Mallado | Meshmixer (Inspector, Sculpt, Separate Shells, Reduce/Remesh, Offset) | Mallas cerradas y capa cortical de ≈1,5 a 2,0 mm |
| 4. Dispositivo | Fusion 360 (Convert Mesh, Combine/Cut con Preserve Tool) | Cuerpos cortical y trabecular, placa lumbar y tornillos tipo Antegra |

## Resultados: propiedades del material

Ecuaciones usadas:

- Densidad aparente (Eltes et al., 2021): `ρ_app [g/cm³] = −0.0829 + 0.0026·HU`
- Módulo de Young (Kopperdahl et al., 2002): `E [MPa] = −34.7 + 3230·ρ_app`

| Vértebra | HU promedio | ρ_app (g/cm³) | E (MPa) | E (GPa) |
|---|---:|---:|---:|---:|
| L1 | 393,994 | 0,941 | 3006,3 | 3,01 |
| L2 | 424,483 | 1,021 | 3262,3 | 3,26 |
| L3 | 426,497 | 1,026 | 3279,3 | 3,28 |
| L4 | 411,129 | 0,986 | 3150,2 | 3,15 |
| L5 | 436,555 | 1,052 | 3363,7 | 3,36 |
| **Promedio** | **418,5** | **1,005** | **3212,4** | **3,21** |

Para reproducir la tabla (solo usa la librería estándar de Python):

```bash
python 02_densidad_modulo/calcular_propiedades.py
```

Los valores de E (3,0 a 3,4 GPa) quedan entre los del hueso trabecular puro (≈0,05 a 0,5 GPa) y los del cortical (≈10 a 20 GPa). Esto es coherente con que la segmentación incluye la vértebra completa, con cortical y trabecular mezclados.

> **Nota:** en la tabla del informe PDF, la fila "Promedio" dice 423,8 HU / 1,019 g/cm³ / 3,26 GPa. El promedio aritmético de L1-L5 es 418,5 HU / 1,005 g/cm³ / 3,21 GPa, que es lo que reportan `Table.csv` y el script.

## Galería

| Segmentación en 3D Slicer | Segment Statistics |
|---|---|
| ![](docs/img/01_segmentacion_slicer.jpg) | ![](docs/img/02_segment_statistics.jpg) |
| **Reparación en Meshmixer** | **Offset para la capa cortical** |
| ![](docs/img/03_reparacion_meshmixer.jpg) | ![](docs/img/04_offset_cortical.jpg) |
| **Cortical y trabecular (Fusion 360)** | **Tornillo modelado desde cero** |
| ![](docs/img/06_cortical_trabecular.jpg) | ![](docs/img/07_tornillo.jpg) |
| **Placa lumbar** | **Corte sagital con el dispositivo** |
| ![](docs/img/08_placa_lumbar.jpg) | ![](docs/img/10_corte_sagital_dispositivo.jpg) |

## Estructura del repositorio

```
.
├── README.md
├── informe/
│   └── E1-AlejandroLoturco_RubenCaro.pdf     # Informe final
├── 01_segmentacion_3DSlicer/                  # Abrir las escenas .mrml en 3D Slicer
│   ├── 2026-08-06-Scene.mrml / .png
│   ├── 2026-08-08-Scene.mrml / .png
│   ├── 2026-08-15-Scene.mrml / .png
│   ├── Crop Volume ROI.mrk.json, Crop Volume ROI_1.mrk.json
│   ├── Segmentation.seg.nrrd, Segmentation_1.seg.nrrd
│   ├── Vertebra cropped.nrrd, Vertebra cropped_1.nrrd
│   └── stl/  Segmentation_L4.stl, Segmentation_L5.stl, Segmentation_Other.stl
├── 02_densidad_modulo/
│   ├── Table.csv, Table.schema.csv            # Exportados de Segment Statistics
│   ├── calcular_propiedades.py               # HU → ρ_app → E
│   └── resultados.csv
├── 03_mallado_Meshmixer/
│   ├── L4_MS.mix, L5_MS.mix, L5_MS_v2.mix     # Proyectos de Meshmixer
│   └── L5_v2.stl, L5_MS_v2.stl, L5_V1.png     # Mallas reparadas
├── 04_dispositivo_Fusion360/
│   └── antegra.f3z                            # Placa, tornillos y vértebras L4-L5
└── docs/img/                                  # Figuras del README
```

Los archivos de escena `.mrml` buscan sus datos (`.nrrd`, `.mrk.json`) en la misma carpeta, por eso todo lo de 3D Slicer queda junto en `01_segmentacion_3DSlicer/`. La escena del 15 de agosto apunta además al volumen original `Vertebra.nrrd`, que no está en el repositorio; los volúmenes recortados sí están.

## Software

- [3D Slicer](https://www.slicer.org/) (5.x)
- [Autodesk Meshmixer](https://meshmixer.com/)
- [Autodesk Fusion 360](https://www.autodesk.com/products/fusion-360)
- Python 3 (sin dependencias externas)

## Limitaciones

- El espesor cortical se asumió uniforme (offset de ≈1,5 a 2,0 mm), aunque en la realidad varía entre cuerpo vertebral, pedículos y lámina.
- El umbral de segmentación se eligió a mano por inspección visual, sin calibración con fantoma QCT.
- Reducir triángulos de la malla implica un compromiso entre fidelidad geométrica y costo computacional.
- La calidad de la CT (resolución, ruido, volumen parcial) y las correcciones manuales en las facetas introducen variabilidad que depende del operador.

## Referencias

1. P. E. Eltes et al., "Development of a Computer-Aided Design and Finite Element Analysis Combined Method for Affordable Spine Surgical Navigation With 3D-Printed Customized Template," *Front. Surg.*, vol. 7, 583386, 2021. doi:10.3389/fsurg.2020.583386
2. J. Y. Rho, M. C. Hobatho, R. B. Ashman, "Relations of mechanical properties to density and CT numbers in human bone," *Med. Eng. Phys.*, 17(5), 347–355, 1995. doi:10.1016/1350-4533(95)97314-F
3. D. L. Kopperdahl, E. F. Morgan, T. M. Keaveny, "Quantitative computed tomography estimates of the mechanical properties of human vertebral trabecular bone," *J. Orthop. Res.*, 20(4), 801–805, 2002. doi:10.1016/S0736-0266(01)00185-1
4. K. Odeh et al., "Pedicle Screws Challenged: Lumbar Cortical Density and Thickness Are Greater in the Posterior Elements Than in the Pedicles," *Global Spine J.*, 11(2), 220–227, 2021. doi:10.1177/2192568219889361
5. J. D. St. Jeor et al., "Average Lumbar Hounsfield Units Predicts Osteoporosis-Related Complications Following Lumbar Spine Fusion," *Global Spine J.*, 12(5), 851–857, 2022. doi:10.1177/2192568220975365
6. E. F. Morgan, H. H. Bayraktar, T. M. Keaveny, "Trabecular bone modulus-density relationships depend on anatomic site," *J. Biomech.*, 36(7), 897–904, 2003. doi:10.1016/S0021-9290(03)00071-X
7. D. T. Reilly, A. H. Burstein, "The elastic and ultimate properties of compact bone tissue," *J. Biomech.*, 8(6), 393–405, 1975. doi:10.1016/0021-9290(75)90075-5
8. DePuy Synthes, *Antegra® Anterior Lumbar Plate System: Surgical Technique*.

---

*Trabajo académico. Los modelos no están validados para uso clínico.*
