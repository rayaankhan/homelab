# Lenovo ThinkCentre Naming Guide

Lenovo desktop names are useful shorthand, but they are not a complete specification. Lenovo has changed naming systems several times, and not every digit or letter has one permanent meaning.

Always use the model name to identify the family, then use the exact **machine type/model (MTM)** in [Lenovo PSREF](https://psref.lenovo.com/) to verify the CPU, memory slots, storage bays, ports, power supply, and warranty.

## Read a name in layers

Example:

```text
Lenovo ThinkCentre M70s Gen 3
│      │           │ │   └── Product/platform generation
│      │           │ └────── s = Small Form Factor
│      │           └──────── M70 = business-desktop family and tier
│      └──────────────────── ThinkCentre = business desktop
└─────────────────────────── Manufacturer
```

The separate processor name supplies information that the ThinkCentre name does not:

```text
Intel Core i5-12400
           │ │└── Exact processor model
           │ └── 12 = 12th-generation Core
           └──── i5 = processor performance tier
```

Therefore, `M70s Gen 3` does **not** itself mean “12th-generation Intel.” Lenovo offered that product generation with several processors, and the exact listing or MTM must identify which one is installed.

## Product-line names

### ThinkCentre

Lenovo's business-desktop line. It commonly includes:

- **M series:** enterprise/business desktops with stronger manageability, security, and serviceability options.
- **Neo series:** value-oriented small-business desktops.
- **Tiny-in-One (TIO):** monitors designed to accept a compatible Tiny computer.
- **All-in-One (AIO):** computer components integrated behind the display.

ThinkCentre is different from:

- **ThinkPad:** laptops.
- **ThinkStation:** professional workstations.
- **IdeaCentre:** consumer desktops.

## Current M-series tiers

Common modern names include M70, M80, and M90:

- **M70:** essential/value enterprise tier.
- **M80:** mainstream enterprise tier, commonly adding manageability or security options.
- **M90:** premium enterprise tier, commonly offering more configuration, expansion, or management options.

A larger tier number does not automatically mean a faster machine. An M70 with an i5 can outperform an M90 configured with a weaker CPU. Compare the exact processor, graphics engine, RAM, storage, ports, and chassis.

The available tiers and their differences can change between product generations. For example, one generation may give M80/M90 DDR5 or additional M.2/PCIe options while M70 uses DDR4. Do not transfer one generation's specifications to another.

### Intel and AMD clue

In many ThinkCentre M generations:

- **M70/M80/M90** models are Intel-based.
- **M75** models are AMD-based.

This is a useful clue, not a universal decoding rule. Verify the actual processor.

## Neo-series tiers

Examples include:

- `ThinkCentre Neo 30s Gen 5`
- `ThinkCentre Neo 50s Gen 3`
- `ThinkCentre Neo 50q Gen 4`

Within the same Neo generation, a larger number usually indicates a higher product tier. Neo systems are generally positioned below the enterprise M series and may offer fewer RAM slots, storage positions, management features, or premium security options.

That does not make Neo unsuitable for a home server. The Neo 50s Gen 3, for example, has replaceable RAM, an M.2 NVMe slot, a SATA bay, PCIe slots, and a standard Intel desktop processor—enough for this project's expected workload.

## Form-factor suffixes

These suffixes are among the most dependable parts of a current ThinkCentre name:

- **`q` — Tiny:** approximately one-litre mini desktop, such as `M70q` or `M920q`.
- **`s` — Small Form Factor (SFF):** compact desktop with internal drive and low-profile PCIe expansion, such as `M70s`.
- **`t` — Tower:** larger desktop with more physical expansion room, such as `M70t`.
- **`a` — All-in-One:** computer integrated with a display, such as `M90a`.

Less-common product names include:

- **Nano (`n` in some older names):** smaller than Tiny and more restricted.
- **Ultra:** compact workstation class between Tiny and a conventional desktop.
- **Tiny-in-One/TIO:** modular monitor ecosystem, not a standalone form-factor suffix for an ordinary desktop listing.

Lenovo does not consistently spell out each suffix as an acronym. Treat the model-to-form-factor mapping above as the useful rule.

### Practical form-factor meaning

#### Tiny (`q`)

- Approximately 1 litre.
- Usually two SO-DIMM laptop-memory slots.
- Usually one M.2 NVMe position and, on many models, one optional 2.5-inch SATA position.
- Uses an external power adapter.
- Lowest idle power and smallest footprint.
- Limited internal storage and PCIe expansion.

#### Small Form Factor (`s`)

- Usually around 7–9 litres.
- Desktop UDIMM memory.
- Commonly an M.2 NVMe position and one or more SATA bays.
- Low-profile PCIe expansion.
- Internal power supply.
- Best compromise for this homelab when internal expansion matters.

#### Tower (`t`)

- Larger enclosure.
- More room for full-height PCIe cards and storage.
- Easier cooling and component access.
- Uses more physical space and may consume more power depending on configuration.

#### All-in-One (`a`)

- Integrated screen.
- Less modular and unsuitable as the preferred headless home-server form factor.

## What `Gen 3`, `Gen 5`, and similar labels mean

`Gen N` identifies the generation of that Lenovo product family, not the Intel CPU generation.

Examples:

- `M70s Gen 3` was commonly configured with 12th-generation Intel processors.
- `M70s Gen 5` was commonly configured with 14th-generation Intel processors.
- `Neo 50q Gen 4` can contain a processor whose Intel generation does not equal four.

There is no safe formula such as:

```text
Lenovo Gen 3 = Intel 3rd generation
```

The platform generation helps compare two versions of the same Lenovo family, but the CPU must still be read separately.

## Older three-digit M-series names

Older systems use names such as:

- `M710q`
- `M720s`
- `M920q`
- `M920s`

A useful interpretation is:

```text
M920q
││ │└── q = Tiny
││ └── 20 = platform/model iteration
│└──── 9 = higher M-series tier
└───── M = ThinkCentre M family
```

Similarly:

- `M720` and `M920` are broadly from the same platform era but different business tiers.
- `M710` is an earlier platform iteration than `M720`.
- `M920` may add enterprise management, security, chipset, or configuration options over `M720`.

This decomposition is a **buying heuristic**, not a formal promise that every digit always maps to one feature. It does not identify the CPU generation. An M920 may have an 8th- or 9th-generation processor depending on its exact configuration.

Lenovo later changed to names such as `M70s Gen 3`, so do not compare `M920` and `M90 Gen 2` by treating their numbers as one continuous sequence.

## ThinkStation P-series names

The P series belongs to **ThinkStation**, not ThinkCentre.

Older examples:

- `ThinkStation P330`
- `ThinkStation P340`
- `ThinkStation P350`
- `ThinkStation P360`

These numbers identify successive workstation families/platforms. They do not directly identify Intel CPU generation. Each may be offered as Tiny, SFF, Tower, or another chassis, and with multiple processors and GPUs.

The current workstation hierarchy uses names such as:

- **P3:** entry workstation, available in Tiny, Ultra, and Tower variants.
- **P5:** scalable midrange workstation.
- **P7:** high-end single-socket workstation.
- **P8/PX:** top-end workstation platforms.

Workstation branding usually indicates certification, professional GPU options, stronger power/cooling, ECC options on some configurations, and expansion—not automatic suitability for a media server. An old P330 can still have the same generation of Intel media engine as an M720/M920.

## Intel processor names found inside ThinkCentres

### Examples

```text
i5-8500
│  └──── 8th-generation Core, exact model 8500
└─────── Core i5 tier

i5-12400
│  └──── 12th-generation Core, exact model 12400
└─────── Core i5 tier

i5-12500T
│  │   └ T = lower-power desktop variant
│  └──── 12th-generation Core, exact model 12500
└─────── Core i5 tier
```

For traditional Intel Core names:

- `i3`, `i5`, `i7`, and `i9` indicate CPU market/performance tiers.
- In a five-digit model such as `12400`, the leading `12` indicates 12th generation.
- In a four-digit model such as `8500`, the leading `8` indicates 8th generation.

### Common Intel suffixes

- **No suffix:** ordinary desktop processor, such as i5-12400.
- **`T`:** lower-power desktop model often used in Tiny systems.
- **`F`:** no integrated GPU. Avoid for Jellyfin because Intel Quick Sync is unavailable.
- **`K`:** unlocked, higher-power enthusiast processor. Usually unnecessary for this server.
- **`U`:** mobile efficiency-oriented processor.
- **`H`:** higher-performance mobile processor.

Intel has introduced newer `Core` and `Core Ultra` naming that does not follow the older `i5-12400` pattern. For those processors, look up the exact model rather than inferring from the ThinkCentre name.

## Graphics names relevant to Jellyfin

The graphics block is part of the CPU configuration, not encoded reliably by the ThinkCentre model.

Examples:

- **Intel UHD 630:** common with 8th/9th-generation desktop Core CPUs; handles H.264 and HEVC 10-bit Quick Sync but not AV1 hardware decoding.
- **Intel UHD 730:** common with processors such as i5-12400; newer media architecture with AV1 hardware decoding.
- **Intel UHD 770:** common with processors such as i5-12500; more execution resources and, on that processor, two multi-format codec engines.

Never assume that a discrete NVIDIA Quadro/RTX card makes a machine better for Jellyfin. Modern Intel Quick Sync may be more efficient, and a CPU ending in `F` has no Intel integrated graphics even if the chassis name is otherwise identical.

## Machine type/model (MTM)

A listing may show a code such as:

```text
11T0S00200
```

This is Lenovo's machine type/model identifier:

- The first four characters commonly identify the machine type, such as `11T0`.
- The complete code identifies a regional/configuration SKU.
- Additional suffixes may indicate region, sales channel, or factory configuration.

Do not attempt to decode every remaining character manually. Enter the complete MTM into:

- [Lenovo PSREF](https://psref.lenovo.com/)
- [Lenovo Warranty Lookup](https://pcsupport.lenovo.com/warranty-lookup)
- [Lenovo Support](https://pcsupport.lenovo.com/)

The serial number identifies the individual unit; the MTM identifies its model/configuration family. A refurbished seller should provide both before purchase.

## Worked examples

### ThinkCentre M720s

```text
ThinkCentre = business desktop
M           = M-series family
7           = lower tier than the corresponding M9 model
20          = older platform/model iteration
s           = Small Form Factor
i5-8500     = exact 8th-generation Intel processor in the listing
```

The name alone does not guarantee i5-8500; another M720s configuration could use a different CPU.

### ThinkCentre M920q

```text
ThinkCentre = business desktop
M           = M-series family
9           = premium tier for that platform era
20          = older platform/model iteration
q           = Tiny
i5-8500T    = exact lower-power 8th-generation CPU in the listing
```

### ThinkCentre M70s Gen 3

```text
ThinkCentre = business desktop
M70         = essential/value enterprise tier
s           = Small Form Factor
Gen 3       = third generation of this Lenovo product family
i5-12400    = exact 12th-generation CPU, if specified
```

### ThinkCentre M80s Gen 3

```text
M80         = mainstream enterprise tier above M70
s           = Small Form Factor
Gen 3       = third generation of the M80s family
i5-12500    = exact CPU in the listing
```

For this generation, official specifications show DDR5 and potentially more storage/configuration options than M70s Gen 3. That difference must be rechecked for another generation.

### ThinkCentre Neo 50s Gen 3

```text
Neo         = value/small-business family
50          = Neo product tier
s           = Small Form Factor
Gen 3       = third generation of this Neo family
i5-12400    = exact 12th-generation CPU in the selected configuration
```

### ThinkStation P360

```text
ThinkStation = workstation, not ThinkCentre
P            = workstation family
360          = workstation platform/model generation
Tiny/Tower   = form factor must be stated separately
CPU/GPU      = exact configuration must be checked
```

## What the name cannot tell you

Never infer these only from a family name:

- Exact CPU.
- Intel integrated-GPU model.
- Number of installed RAM sticks.
- Maximum RAM for that exact motherboard/CPU combination.
- Whether Wi-Fi is installed.
- Whether a SATA caddy and cable are included.
- Whether the M.2 slot is populated.
- Power-supply wattage.
- PCIe riser availability in a Tiny model.
- Warranty status.
- Region-specific ports.

## Purchase decoding checklist

For every listing, record:

1. Full product name.
2. Exact CPU, including suffix.
3. Form factor: Tiny, SFF, or Tower.
4. Full MTM.
5. Serial number for warranty lookup.
6. Installed RAM as number × capacity, such as `1 × 8 GB`.
7. RAM slot count and supported maximum from PSREF.
8. SSD type: SATA or M.2 NVMe, plus physical size.
9. Empty SATA bays and whether caddies/cables are included.
10. Integrated graphics model and Quick Sync support.
11. Ethernet speed and available USB generation.
12. Warranty, returns, final tax-inclusive price, and photographs of the actual unit.

If a seller provides only “Lenovo ThinkCentre, i5, 9th generation,” the listing is not specific enough to purchase.

## Official references

- [Lenovo PSREF](https://psref.lenovo.com/)
- [Lenovo ThinkCentre product reference, September 2026](https://psref.lenovo.com/syspool/Sys/i_pdf/ThinkCentre.pdf)
- [Lenovo M70/M80/M90 positioning](https://news.lenovo.com/pressroom/press-releases/lenovo-pc-devices-place-security-and-manageability-center-stage-featuring-latest-10th-gen-intel-core-vpro-processors/)
- [ThinkCentre M70s Gen 3 specification](https://psref.lenovo.com/syspool/Sys/PDF/ThinkCentre/ThinkCentre_M70s_Gen_3/ThinkCentre_M70s_Gen_3_Spec.PDF)
- [ThinkCentre M70q Gen 3 specification](https://psref.lenovo.com/syspool/Sys/PDF/ThinkCentre/ThinkCentre_M70q_Gen_3/ThinkCentre_M70q_Gen_3_Spec.PDF)
- [ThinkCentre Neo 50s specification](https://psref.lenovo.com/syspool/Sys/PDF/ThinkCentre/ThinkCentre_neo_50s/ThinkCentre_neo_50s_Spec.PDF)
- [Lenovo ThinkStation overview](https://www.lenovo.com/us/en/thinkstations/)
- [Jellyfin Intel hardware acceleration](https://jellyfin.org/docs/general/post-install/transcoding/hardware-acceleration/intel/)
