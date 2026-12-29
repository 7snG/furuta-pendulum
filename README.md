# Furuta Pendulum – Hybrid & Optimal Control with HIL and Digital Twin

Ain Shams University, Faculty of Engineering – Mechatronics Department
MCT411 Hybrid Control · MCT413s Control Systems Design (2) · MCT414 Modern Control – Fall 2026  
**Team 1 · Section 1**

![Prototype](docs/images/p_rig.jpg)

A rotary inverted (Furuta) pendulum. It is swung up with an energy-based law and balanced with LQR, pole placement or PID, switched by a Stateflow hybrid supervisor. The controller runs in real time on an Arduino Mega (HIL, 200 Hz), and a Simscape digital twin and a Simulink dashboard follow the real encoders.

- **Demo video:** https://drive.google.com/file/d/1D_j-x2kgPBQhwfLHa6TQtjbQPgL1hbFB/view?usp=sharing
- **Simulink models & code:** https://github.com/7snG/furuta-pendulum
- **Full report:** [docs/Furuta_Pendulum_Report_Team1.pdf](docs/Furuta_Pendulum_Report_Team1.pdf)

---

## Repository structure

```
furuta-pendulum/
├── startup.m                     adds all folders to the MATLAB path (run first)
├── simulation/
│   ├── furuta_params.m           model parameters, A/B matrices, PID, pole-placement and LQR gains
│   ├── Furuta_Unified.slx        Simscape plant + Stateflow (swing-up, LQR / PP / PID via ctrl_type)
│   └── separated_models/         open_loop, Assem2_PID, pole_placment, LQR_Model
├── hardware/
│   ├── hil_params_torque.m       hardware model (motor back-EMF, reflected inertia) and hardware gains
│   ├── HIL_Mega_fixed3.slx       final HIL model for the Arduino Mega (3 controllers, telemetry to the twin)
│   └── HIL_Mega_DT.slx           HIL model with start/stop from the dashboard (LQR)
├── digital_twin/
│   ├── HIL_DigitalTwin.slx       PC model: serial receive → Simscape twin (motion input)
│   └── serial_btn_send.m         helper used by the dashboard (serial start/stop + angles)
├── cad/
│   ├── Assem2_DataFile.m         smimport data file (masses, inertias, transforms)
│   └── *.STEP                    SolidWorks parts used by the Simscape models
└── docs/
    ├── Furuta_Pendulum_Report_Team1.pdf
    └── images/
```

## Requirements

- MATLAB / Simulink **R2022b**: Simscape, Simscape Multibody, Stateflow, Control System Toolbox
- Simulink Support Package for Arduino Hardware (HIL)
- Instrument Control Toolbox (serial receive on the PC for the twin and dashboard)

## How to run

**Simulation**

```matlab
startup                 % adds all folders to the path
furuta_params           % parameters and gains
open_system('Furuta_Unified')   % set ctrl_type: 1 = LQR, 2 = pole placement, 3 = PID
```

**Hardware (HIL)**

```matlab
startup
hil_params_torque       % hardware gains, Ts_hil = 5 ms
open_system('HIL_Mega_fixed3')  % set ctrl_type and pwm_deadzone, then Build, Deploy & Start
```

Power the rig with the pendulum **hanging and still**: the pendulum encoder is zeroed at power-up.

**Digital twin and dashboard (PC)**

```matlab
open_system('HIL_DigitalTwin')  % set the COM port of the Mega, then Run
```

## Hardware

| Item | Part | Arduino Mega pins |
|---|---|---|
| Motor | JGA25-370 12 V, 200 rpm, gearbox ≈ 30:1 | – |
| Driver | TB6612FNG | PWMA D9, AIN1 D7, AIN2 D8 |
| Arm encoder | motor quadrature, 1960 counts/rev | D3 / D2 |
| Pendulum encoder | 600 PPR quadrature (2400 counts/rev) | D18 / D19 |
| PC link | USB serial 115200 baud | Serial 0 |

![HIL architecture](docs/images/f_hil_arch.png)

## Hybrid supervisor (hardware)

![Stateflow](docs/images/f_sf_hw.png)

- **SwingUp:** energy pumping τ = −k_E (E − E_ref) tanh(c·α̇·cos α), with arm centring.
- **Stabilize:** entered when |α| < 20° and |α̇| < 12 rad/s; falls back to SwingUp at |α| > 35°.
- **SafeStop:** |θ₀| > 5 rad, τ = 0 (latched).

## Results

| | LQR | Pole placement | PID |
|---|---|---|---|
| Settling time ±2° (simulation, 10° start) | 0.44 s | 0.68 s | 0.18 s |
| Peak torque (simulation) | 0.096 N·m | 0.032 N·m | 0.069 N·m |

On hardware the rig swings up in about 0.7 s and balances for more than 46 s, with α within about ±6°.

![Experimental run](docs/images/p_scope.jpg)

## Team

| Member | ID | Task |
|---|---|---|
| Mohamed Ashraf Osman Sayed Ahmed | 2102007 | Pole placement & swing-up |
| Ahmed Essam Eldin Ahmed Haroun | 2201429 | Modelling & stability analysis |
| Hassan Gamal Elhag Ahmed | 2101605 | HIL implementation |
| Mustafa Ahmed Bashir Ibrahim | 2101419 | Stateflow supervisor |
| Mohamed Osman Elobeid Elamin | 2200714 | Digital twin & dashboard |
| Ahmed Mohamed Ahmed Osman | 18W8143 | Mechanical hardware & electronics |
| Tarek Elsayed Mohamed Elsawy Mohamed | 2200651 | LQR controller |
| Ali Adel Ali Ibrahim Ali Ghandour | 2200269 | PID controller |
