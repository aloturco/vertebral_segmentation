"""
Conversion HU -> densidad aparente -> modulo de Young para las vertebras L1-L5.

  rho_app [g/cm3] = -0.0829 + 0.0026 * HU        (Eltes et al., 2021)
  E [MPa]         = -34.7 + 3230 * rho_app       (Kopperdahl et al., 2002)

Los HU promedio salen de Segment Statistics (3D Slicer).
Uso:  python calcular_propiedades.py      (solo libreria estandar)
"""
import csv
from pathlib import Path

HU_PROMEDIO = {
    "L1": 393.994,
    "L2": 424.483,
    "L3": 426.497,
    "L4": 411.129,
    "L5": 436.555,
}


def densidad_aparente(hu: float) -> float:
    return -0.0829 + 0.0026 * hu


def modulo_young_mpa(rho: float) -> float:
    return -34.7 + 3230 * rho


def main() -> None:
    filas = []
    for vertebra, hu in HU_PROMEDIO.items():
        rho = densidad_aparente(hu)
        e = modulo_young_mpa(rho)
        filas.append([vertebra, hu, rho, e, e / 1000])

    n = len(filas)
    prom = ["Promedio L1-L5"] + [sum(f[i] for f in filas) / n for i in range(1, 5)]

    print(f"{'Vertebra':<15}{'HU':>10}{'rho (g/cm3)':>14}{'E (MPa)':>11}{'E (GPa)':>10}")
    for f in filas + [prom]:
        print(f"{f[0]:<15}{f[1]:>10.3f}{f[2]:>14.3f}{f[3]:>11.1f}{f[4]:>10.2f}")

    salida = Path(__file__).with_name("resultados.csv")
    with salida.open("w", newline="", encoding="utf-8") as fh:
        w = csv.writer(fh)
        w.writerow(["vertebra", "hu_promedio", "densidad_aparente_g_cm3", "E_MPa", "E_GPa"])
        for f in filas + [prom]:
            w.writerow([f[0], f"{f[1]:.3f}", f"{f[2]:.3f}", f"{f[3]:.1f}", f"{f[4]:.2f}"])
    print(f"\nGuardado en {salida.name}")


if __name__ == "__main__":
    main()
