# GLSL Studies

Procedural studies from [gokayfem/glsl-studies](https://github.com/gokayfem/glsl-studies) (MIT, GLSL ES 3.00)
as Shader Graph nodes for Unity 6.5 and URP. A transpiler converts the GLSL to HLSL, so the collection
re-syncs with upstream instead of being ported by hand. Namespace `ConfusedGameDev.GlslStudies`.

**Status: M2, Tiers A and B, and Bake.** 138 studies are Shader Graph nodes with a sample graph, a parity
result and a cost rating: the 47 function modules of Tier A (Sculpt 28, Materials 19) and 91 flat-pattern
studies of Tier B (Textiles, Plants, Print, Animal, Wear, Mechanical, Ice). Any of them can be baked to
textures and a stock URP Lit material (see Baking).
Costs: <!-- costsummary -->51 Cheap, 43 Medium, 44 Heavy on NVIDIA GeForce RTX 4070 Laptop GPU (Direct3D12)<!-- /costsummary -->.

<!-- studies:begin -->
| Study | Tier | Node (search "GLSL Studies") | Provider key | Parity (dB) | Cost at 1080p | Sample |
| --- | --- | --- | --- | --: | --- | --- |
| `sculpt/01_terrace` | A | Sculpt / Terrace | `cgd.glslstudies.sculpt.terrace` | 84.68 | Cheap, 0.3 ms | `Graphs/sculpt/Terrace Sample` |
| `sculpt/02_polish` | A | Sculpt / Polish | `cgd.glslstudies.sculpt.polish` | 56.64 | Medium, 1.1 ms | `Graphs/sculpt/Polish Sample` |
| `sculpt/03_crater` | A | Sculpt / Crater Field | `cgd.glslstudies.sculpt.crater` | 71.99 | Medium, 2.8 ms | `Graphs/sculpt/Crater Field Sample` |
| `sculpt/04_mudcrack` | A | Sculpt / Mud Crack | `cgd.glslstudies.sculpt.mudcrack` | 43.84 | Heavy, 4.1 ms | `Graphs/sculpt/Mud Crack Sample` |
| `sculpt/05_hammered` | A | Sculpt / Hammered Metal | `cgd.glslstudies.sculpt.hammered` | 42.58 | Medium, 2.0 ms | `Graphs/sculpt/Hammered Sample` |
| `sculpt/06_scales` | A | Sculpt / Scales | `cgd.glslstudies.sculpt.scales` | 66.05 | Cheap, 0.7 ms | `Graphs/sculpt/Scales Sample` |
| `sculpt/07_knurl` | A | Sculpt / Knurl | `cgd.glslstudies.sculpt.knurl` | inf | Cheap, 0.1 ms | `Graphs/sculpt/Knurl Sample` |
| `sculpt/08_panels` | A | Sculpt / Hull Panels | `cgd.glslstudies.sculpt.panels` | inf | Cheap, 0.4 ms | `Graphs/sculpt/Hull Panels Sample` |
| `sculpt/09_strata` | A | Sculpt / Strata | `cgd.glslstudies.sculpt.strata` | 66.02 | Medium, 1.8 ms | `Graphs/sculpt/Strata Sample` |
| `sculpt/10_weave` | A | Sculpt / Weave | `cgd.glslstudies.sculpt.weave` | 59.99 | Medium, 1.0 ms | `Graphs/sculpt/Weave Sample` |
| `sculpt/11_claystrips` | A | Sculpt / Clay Strips | `cgd.glslstudies.sculpt.claystrips` | 82.40 | Heavy, 5.9 ms | `Graphs/sculpt/Clay Strips Sample` |
| `sculpt/12_facetnoise` | A | Sculpt / Facet Noise | `cgd.glslstudies.sculpt.facetnoise` | 67.87 | Cheap, 0.1 ms | `Graphs/sculpt/Facet Noise Sample` |
| `sculpt/13_chiseledge` | A | Sculpt / Chisel Face | `cgd.glslstudies.sculpt.chiseledge` | 61.52 | Cheap, 0.2 ms | `Graphs/sculpt/Chisel Face Sample` |
| `sculpt/14_trimfacet` | A | Sculpt / Trim Facet | `cgd.glslstudies.sculpt.trimfacet` | inf | Medium, 3.5 ms | `Graphs/sculpt/Trim Facet Sample` |
| `sculpt/15_fracture` | A | Sculpt / Fracture | `cgd.glslstudies.sculpt.fracture` | 71.32 | Heavy, 43.5 ms | `Graphs/sculpt/Fracture Sample` |
| `sculpt/16_damgroove` | A | Sculpt / Dam Groove | `cgd.glslstudies.sculpt.damgroove` | 74.11 | Cheap, 0.3 ms | `Graphs/sculpt/Dam Groove Sample` |
| `sculpt/17_weldbead` | A | Sculpt / Weld Bead | `cgd.glslstudies.sculpt.weldbead` | 86.41 | Cheap, 0.3 ms | `Graphs/sculpt/Weld Bead Sample` |
| `sculpt/18_peellayer` | A | Sculpt / Peeling Paint | `cgd.glslstudies.sculpt.peellayer` | 50.81 | Medium, 1.3 ms | `Graphs/sculpt/Peeling Paint Sample` |
| `sculpt/19_gyroidinfill` | A | Sculpt / 3D Print Infill | `cgd.glslstudies.sculpt.gyroidinfill` | 102.32 | Cheap, 0.1 ms | `Graphs/sculpt/3D Print Infill Sample` |
| `sculpt/20_wrinkle` | A | Sculpt / Cloth Wrinkles | `cgd.glslstudies.sculpt.wrinkle` | 66.15 | Cheap, 0.5 ms | `Graphs/sculpt/Cloth Wrinkles Sample` |
| `sculpt/21_edge_finish` | A | Sculpt / Edge Finish | `cgd.glslstudies.sculpt.edge_finish` | inf | Cheap, 0.0 ms | `Graphs/sculpt/Edge Finish Sample` |
| `sculpt/22_local_scrape` | A | Sculpt / Local Scrape | `cgd.glslstudies.sculpt.local_scrape` | inf | Cheap, 0.0 ms | `Graphs/sculpt/Local Scrape Sample` |
| `sculpt/23_profile_engrave` | A | Sculpt / Profile Engrave | `cgd.glslstudies.sculpt.profile_engrave` | inf | Cheap, 0.0 ms | `Graphs/sculpt/Profile Engrave Sample` |
| `sculpt/24_outline_stamp` | A | Sculpt / Outline Stamp | `cgd.glslstudies.sculpt.outline_stamp` | inf | Cheap, 0.0 ms | `Graphs/sculpt/Outline Stamp Sample` |
| `sculpt/25_stepped_pocket` | A | Sculpt / Stepped Pocket | `cgd.glslstudies.sculpt.stepped_pocket` | inf | Cheap, 0.0 ms | `Graphs/sculpt/Stepped Pocket Sample` |
| `sculpt/26_fitted_inlay` | A | Sculpt / Fitted Inlay | `cgd.glslstudies.sculpt.fitted_inlay` | inf | Cheap, 0.0 ms | `Graphs/sculpt/Fitted Inlay Sample` |
| `sculpt/27_pinch_crease` | A | Sculpt / Pinch Crease | `cgd.glslstudies.sculpt.pinch_crease` | inf | Cheap, 0.0 ms | `Graphs/sculpt/Pinch Crease Sample` |
| `sculpt/28_scallop_gouge` | A | Sculpt / Scallop Gouge | `cgd.glslstudies.sculpt.scallop_gouge` | 99.31 | Cheap, 0.8 ms | `Graphs/sculpt/Scallop Gouge Sample` |
| `materials/01_feather` | A | Materials / Feather Vane | `cgd.glslstudies.materials.feather` | inf | Cheap, 0.3 ms | `Graphs/materials/Feather Sample` |
| `materials/02_brocade` | A | Materials / Silk Brocade | `cgd.glslstudies.materials.brocade` | 79.96 | Medium, 1.9 ms | `Graphs/materials/Brocade Sample` |
| `materials/04_jelly` | A | Materials / Jelly Mould | `cgd.glslstudies.materials.jelly` | 102.32 | Cheap, 0.6 ms | `Graphs/materials/Jelly Sample` |
| `materials/05_citrus` | A | Materials / Citrus Cut | `cgd.glslstudies.materials.citrus` | 67.43 | Medium, 2.1 ms | `Graphs/materials/Citrus Sample` |
| `materials/06_thinfilm` | A | Materials / Soap Film | `cgd.glslstudies.materials.thinfilm` | 75.66 | Medium, 1.0 ms | `Graphs/materials/Thinfilm Sample` |
| `materials/07_endgrain` | A | Materials / Wood Endgrain | `cgd.glslstudies.materials.endgrain` | 62.85 | Medium, 3.3 ms | `Graphs/materials/Endgrain Sample` |
| `materials/08_ferrofluid` | A | Materials / Ferrofluid Peaks | `cgd.glslstudies.materials.ferrofluid` | 97.54 | Heavy, 4.7 ms | `Graphs/materials/Ferrofluid Sample` |
| `materials/09_frost` | A | Materials / Frost Dendrite | `cgd.glslstudies.materials.frost` | 85.33 | Cheap, 1.0 ms | `Graphs/materials/Frost Sample` |
| `materials/10_opal` | A | Materials / Opal Play Of Colour | `cgd.glslstudies.materials.opal` | 42.66 | Heavy, 13.3 ms | `Graphs/materials/Opal Sample` |
| `materials/11_honeycomb` | A | Materials / Paper Honeycomb | `cgd.glslstudies.materials.honeycomb` | 95.33 | Medium, 3.4 ms | `Graphs/materials/Honeycomb Sample` |
| `materials/12_kelp` | A | Materials / Kelp Frond | `cgd.glslstudies.materials.kelp` | 42.31 | Medium, 2.6 ms | `Graphs/materials/Kelp Sample` |
| `materials/13_coral` | A | Materials / Staghorn Coral Section | `cgd.glslstudies.materials.coral` | 89.09 | Heavy, 109.1 ms | `Graphs/materials/Coral Sample` |
| `materials/14_wax` | A | Materials / Wax Runoff (Candle Wall) | `cgd.glslstudies.materials.wax` | 91.52 | Heavy, 5.9 ms | `Graphs/materials/Wax Sample` |
| `materials/15_leather` | A | Materials / Leather Grain | `cgd.glslstudies.materials.leather` | 55.06 | Medium, 1.6 ms | `Graphs/materials/Leather Sample` |
| `materials/16_rosette` | A | Materials / Succulent Rosette (Plan Section) | `cgd.glslstudies.materials.rosette` | 70.53 | Medium, 1.5 ms | `Graphs/materials/Rosette Sample` |
| `materials/17_coiling` | A | Materials / Rope Coil (Stack Wall) | `cgd.glslstudies.materials.coiling` | 96.30 | Cheap, 0.6 ms | `Graphs/materials/Coiling Sample` |
| `materials/18_dew` | A | Materials / Dew Drops | `cgd.glslstudies.materials.dew` | 54.49 | Cheap, 0.2 ms | `Graphs/materials/Dew Sample` |
| `materials/19_damascus` | A | Materials / Damascus Etch | `cgd.glslstudies.materials.damascus` | 51.81 | Cheap, 0.5 ms | `Graphs/materials/Damascus Sample` |
| `materials/20_gills` | A | Materials / Mushroom Gills (Underside) | `cgd.glslstudies.materials.gills` | 91.52 | Cheap, 0.7 ms | `Graphs/materials/Gills Sample` |
| `textiles/01_stockinette_knit_loops` | B | Textiles / Stockinette Knit | `cgd.glslstudies.textiles.stockinette_knit_loops` | 67.64 | Heavy, 14.0 ms | `Graphs/textiles/Stockinette Knit Sample` |
| `textiles/02_cable_knit_crossings` | B | Textiles / Cable Knit Crossings | `cgd.glslstudies.textiles.cable_knit_crossings` | 72.20 | Heavy, 20.6 ms | `Graphs/textiles/Cable Knit Crossings Sample` |
| `textiles/03_crochet_chain` | B | Textiles / Crochet Chain | `cgd.glslstudies.textiles.crochet_chain` | inf | Heavy, 5.0 ms | `Graphs/textiles/Crochet Chain Sample` |
| `textiles/04_bobbin_lace_junctions` | B | Textiles / Bobbin Lace Junctions | `cgd.glslstudies.textiles.bobbin_lace_junctions` | 80.12 | Heavy, 6.4 ms | `Graphs/textiles/Bobbin Lace Junctions Sample` |
| `textiles/05_terry_cloth_loop_pile` | B | Textiles / Terry Cloth Loop Pile | `cgd.glslstudies.textiles.terry_cloth_loop_pile` | 46.05 | Medium, 3.7 ms | `Graphs/textiles/Terry Cloth Loop Pile Sample` |
| `textiles/06_satin_stitch_embroidery_following_a_contour` | B | Textiles / Satin Stitch Embroidery Following a Contour | `cgd.glslstudies.textiles.satin_stitch_embroidery_following_a_contour` | 71.28 | Cheap, 0.3 ms | `Graphs/textiles/Satin Stitch Embroidery Following a Contour Sample` |
| `textiles/07_zipper_teeth_and_slider` | B | Textiles / Zipper Teeth and Slider | `cgd.glslstudies.textiles.zipper_teeth_and_slider` | 61.70 | Cheap, 0.9 ms | `Graphs/textiles/Zipper Teeth and Slider Sample` |
| `textiles/08_two_thread_lockstitch_seam` | B | Textiles / Two Thread Lockstitch Seam | `cgd.glslstudies.textiles.two_thread_lockstitch_seam` | 64.37 | Medium, 3.5 ms | `Graphs/textiles/Two Thread Lockstitch Seam Sample` |
| `textiles/09_quilted_batting_between_stitches` | B | Textiles / Quilted Batting between Stitches | `cgd.glslstudies.textiles.quilted_batting_between_stitches` | 59.92 | Cheap, 0.6 ms | `Graphs/textiles/Quilted Batting between Stitches Sample` |
| `textiles/10_woven_selvedge` | B | Textiles / Woven Selvedge | `cgd.glslstudies.textiles.woven_selvedge` | 75.54 | Cheap, 0.2 ms | `Graphs/textiles/Woven Selvedge Sample` |
| `textiles/11_unraveling_knit_with_a_dropped_stitch` | B | Textiles / Unraveling Knit with a Dropped Stitch | `cgd.glslstudies.textiles.unraveling_knit_with_a_dropped_stitch` | 45.56 | Heavy, 7.9 ms | `Graphs/textiles/Unraveling Knit with a Dropped Stitch Sample` |
| `textiles/12_velvet` | B | Textiles / Velvet | `cgd.glslstudies.textiles.velvet` | 55.70 | Cheap, 1.0 ms | `Graphs/textiles/Velvet Sample` |
| `textiles/13_corduroy` | B | Textiles / Corduroy | `cgd.glslstudies.textiles.corduroy` | 52.96 | Cheap, 0.9 ms | `Graphs/textiles/Corduroy Sample` |
| `textiles/14_chainmail` | B | Textiles / Chainmail | `cgd.glslstudies.textiles.chainmail` | 60.47 | Medium, 1.4 ms | `Graphs/textiles/Chainmail Sample` |
| `textiles/15_sequins` | B | Textiles / Sequins | `cgd.glslstudies.textiles.sequins` | 102.32 | Cheap, 0.9 ms | `Graphs/textiles/Sequins Sample` |
| `plants/01_bark_lenticels` | B | Plants / Bark Lenticels | `cgd.glslstudies.plants.bark_lenticels` | 47.95 | Medium, 2.0 ms | `Graphs/plants/Bark Lenticels Sample` |
| `plants/02_overlapping_bud_scales` | B | Plants / Overlapping Bud Scales | `cgd.glslstudies.plants.overlapping_bud_scales` | 85.75 | Medium, 1.6 ms | `Graphs/plants/Overlapping Bud Scales Sample` |
| `plants/03_pine_cone_opening_with_scale_angle` | B | Plants / Pine Cone Opening with Scale Angle | `cgd.glslstudies.plants.pine_cone_opening_with_scale_angle` | 57.33 | Heavy, 60.7 ms | `Graphs/plants/Pine Cone Opening with Scale Angle Sample` |
| `plants/04_tendril_coiling_around_a_support` | B | Plants / Tendril Coiling around a Support | `cgd.glslstudies.plants.tendril_coiling_around_a_support` | 58.81 | Heavy, 15.6 ms | `Graphs/plants/Tendril Coiling around a Support Sample` |
| `plants/05_buttress_root_flare` | B | Plants / Buttress Root Flare | `cgd.glslstudies.plants.buttress_root_flare` | 44.67 | Heavy, 6.5 ms | `Graphs/plants/Buttress Root Flare Sample` |
| `plants/06_hanging_aerial_roots` | B | Plants / Hanging Aerial Roots | `cgd.glslstudies.plants.hanging_aerial_roots` | 92.04 | Heavy, 8.3 ms | `Graphs/plants/Hanging Aerial Roots Sample` |
| `plants/07_recurved_stem_prickles` | B | Plants / Recurved Stem Prickles | `cgd.glslstudies.plants.recurved_stem_prickles` | 42.22 | Heavy, 9.5 ms | `Graphs/plants/Recurved Stem Prickles Sample` |
| `plants/08_winged_samara_seed` | B | Plants / Winged Samara Seed | `cgd.glslstudies.plants.winged_samara_seed` | 66.40 | Cheap, 1.0 ms | `Graphs/plants/Winged Samara Seed Sample` |
| `plants/09_packed_pomegranate_arils` | B | Plants / Packed Pomegranate Arils | `cgd.glslstudies.plants.packed_pomegranate_arils` | 41.92 | Medium, 1.7 ms | `Graphs/plants/Packed Pomegranate Arils Sample` |
| `plants/10_seed_pod_splitting_along_a_seam` | B | Plants / Seed Pod Splitting along a Seam | `cgd.glslstudies.plants.seed_pod_splitting_along_a_seam` | 50.11 | Medium, 1.8 ms | `Graphs/plants/Seed Pod Splitting along a Seam Sample` |
| `plants/11_sunflower_seed_head_packing` | B | Plants / Sunflower Seed Head Packing | `cgd.glslstudies.plants.sunflower_seed_head_packing` | 63.99 | Medium, 1.3 ms | `Graphs/plants/Sunflower Seed Head Packing Sample` |
| `plants/12_birch_bark` | B | Plants / Birch Bark | `cgd.glslstudies.plants.birch_bark` | 59.69 | Medium, 1.7 ms | `Graphs/plants/Birch Bark Sample` |
| `plants/13_pine_bark_plates` | B | Plants / Pine Bark Plates | `cgd.glslstudies.plants.pine_bark_plates` | 48.29 | Cheap, 1.0 ms | `Graphs/plants/Pine Bark Plates Sample` |
| `plants/14_rose_petals` | B | Plants / Rose Petals | `cgd.glslstudies.plants.rose_petals` | 70.08 | Heavy, 8.0 ms | `Graphs/plants/Rose Petals Sample` |
| `plants/15_strawberry` | B | Plants / Strawberry | `cgd.glslstudies.plants.strawberry` | 44.38 | Cheap, 0.9 ms | `Graphs/plants/Strawberry Sample` |
| `print/01_folded_paper_crease_with_sheet_thickness` | B | Print / Folded Paper Crease with Sheet Thickness | `cgd.glslstudies.print.folded_paper_crease_with_sheet_thickness` | 93.87 | Heavy, 10.0 ms | `Graphs/print/Folded Paper Crease with Sheet Thickness Sample` |
| `print/02_corrugated_cardboard_cutaway` | B | Print / Corrugated Cardboard Cutaway | `cgd.glslstudies.print.corrugated_cardboard_cutaway` | 63.16 | Heavy, 9.8 ms | `Graphs/print/Corrugated Cardboard Cutaway Sample` |
| `print/03_translucent_watermark` | B | Print / Translucent Watermark | `cgd.glslstudies.print.translucent_watermark` | 77.15 | Cheap, 0.9 ms | `Graphs/print/Translucent Watermark Sample` |
| `print/04_letterpress_impression_with_ink_squeeze` | B | Print / Letterpress Impression with Ink Squeeze | `cgd.glslstudies.print.letterpress_impression_with_ink_squeeze` | 84.23 | Medium, 1.8 ms | `Graphs/print/Letterpress Impression with Ink Squeeze Sample` |
| `print/05_offset_halftone_rosette` | B | Print / Offset Halftone Rosette | `cgd.glslstudies.print.offset_halftone_rosette` | 87.84 | Medium, 1.1 ms | `Graphs/print/Offset Halftone Rosette Sample` |
| `print/06_misregistered_colour_separations` | B | Print / Misregistered Colour Separations | `cgd.glslstudies.print.misregistered_colour_separations` | 93.87 | Medium, 1.5 ms | `Graphs/print/Misregistered Colour Separations Sample` |
| `print/07_watercolor_pigment_gathering_at_a_drying_edge` | B | Print / Watercolor Pigment Gathering at a Drying Edge | `cgd.glslstudies.print.watercolor_pigment_gathering_at_a_drying_edge` | 91.41 | Medium, 1.1 ms | `Graphs/print/Watercolor Pigment Gathering at a Drying Edge Sample` |
| `print/08_watercolor_backrun_bloom` | B | Print / Watercolor Backrun Bloom | `cgd.glslstudies.print.watercolor_backrun_bloom` | 98.64 | Medium, 1.7 ms | `Graphs/print/Watercolor Backrun Bloom Sample` |
| `print/09_graphite_catching_on_paper_tooth` | B | Print / Graphite Catching on Paper Tooth | `cgd.glslstudies.print.graphite_catching_on_paper_tooth` | 93.47 | Cheap, 0.8 ms | `Graphs/print/Graphite Catching on Paper Tooth Sample` |
| `print/10_dry_brush_bristle_skips` | B | Print / Dry Brush Bristle Skips | `cgd.glslstudies.print.dry_brush_bristle_skips` | 88.11 | Cheap, 0.6 ms | `Graphs/print/Dry Brush Bristle Skips Sample` |
| `print/11_combed_marbling_bands` | B | Print / Combed Marbling Bands | `cgd.glslstudies.print.combed_marbling_bands` | 99.31 | Cheap, 0.8 ms | `Graphs/print/Combed Marbling Bands Sample` |
| `animal/01_human_iris_fibres_responding_to_pupil_dilation` | B | Animal / Human Iris Fibres Responding to Pupil Dilation | `cgd.glslstudies.animal.human_iris_fibres_responding_to_pupil_dilation` | 71.43 | Cheap, 0.4 ms | `Graphs/animal/Human Iris Fibres Responding to Pupil Dilation Sample` |
| `animal/02_compound_eye_facets` | B | Animal / Compound Eye Facets | `cgd.glslstudies.animal.compound_eye_facets` | 58.07 | Medium, 1.0 ms | `Graphs/animal/Compound Eye Facets Sample` |
| `animal/03_gecko_toe_pad_lamellae` | B | Animal / Gecko Toe Pad Lamellae | `cgd.glslstudies.animal.gecko_toe_pad_lamellae` | 87.54 | Heavy, 24.8 ms | `Graphs/animal/Gecko Toe Pad Lamellae Sample` |
| `animal/04_ridged_butterfly_wing_scales` | B | Animal / Ridged Butterfly Wing Scales | `cgd.glslstudies.animal.ridged_butterfly_wing_scales` | 88.22 | Heavy, 50.9 ms | `Graphs/animal/Ridged Butterfly Wing Scales Sample` |
| `animal/05_radial_limpet_shell_ribs` | B | Animal / Radial Limpet Shell Ribs | `cgd.glslstudies.animal.radial_limpet_shell_ribs` | 98.64 | Heavy, 17.9 ms | `Graphs/animal/Radial Limpet Shell Ribs Sample` |
| `animal/06_chambered_nautilus_spiral` | B | Animal / Chambered Nautilus Spiral | `cgd.glslstudies.animal.chambered_nautilus_spiral` | 95.95 | Heavy, 7.4 ms | `Graphs/animal/Chambered Nautilus Spiral Sample` |
| `animal/07_hinged_bivalve_shell_with_growth_lines` | B | Animal / Hinged Bivalve Shell with Growth Lines | `cgd.glslstudies.animal.hinged_bivalve_shell_with_growth_lines` | 90.56 | Heavy, 11.9 ms | `Graphs/animal/Hinged Bivalve Shell with Growth Lines Sample` |
| `animal/08_sea_urchin_spine_sockets` | B | Animal / Sea Urchin Spine Sockets | `cgd.glslstudies.animal.sea_urchin_spine_sockets` | 80.92 | Heavy, 12.2 ms | `Graphs/animal/Sea Urchin Spine Sockets Sample` |
| `animal/09_beetle_wing_cases_opening_along_a_seam` | B | Animal / Beetle Wing Cases Opening along a Seam | `cgd.glslstudies.animal.beetle_wing_cases_opening_along_a_seam` | 85.72 | Heavy, 22.3 ms | `Graphs/animal/Beetle Wing Cases Opening along a Seam Sample` |
| `animal/10_suction_cup_with_a_deformable_sealing_rim` | B | Animal / Suction Cup with a Deformable Sealing Rim | `cgd.glslstudies.animal.suction_cup_with_a_deformable_sealing_rim` | 87.84 | Heavy, 72.4 ms | `Graphs/animal/Suction Cup with a Deformable Sealing Rim Sample` |
| `animal/11_jointed_insect_antenna` | B | Animal / Jointed Insect Antenna | `cgd.glslstudies.animal.jointed_insect_antenna` | 104.08 | Heavy, 110.5 ms | `Graphs/animal/Jointed Insect Antenna Sample` |
| `animal/12_snake_scales` | B | Animal / Snake Scales | `cgd.glslstudies.animal.snake_scales` | 107.09 | Heavy, 27.7 ms | `Graphs/animal/Snake Scales Sample` |
| `animal/13_fish_scales` | B | Animal / Fish Scales | `cgd.glslstudies.animal.fish_scales` | 104.08 | Medium, 1.2 ms | `Graphs/animal/Fish Scales Sample` |
| `wear/01_directional_scuff_scratches` | B | Wear / Directional Scuff Scratches | `cgd.glslstudies.wear.directional_scuff_scratches` | 90.19 | Cheap, 0.7 ms | `Graphs/wear/Directional Scuff Scratches Sample` |
| `wear/02_contact_wear_on_handled_high_spots` | B | Wear / Contact Wear on Handled High Spots | `cgd.glslstudies.wear.contact_wear_on_handled_high_spots` | 98.64 | Medium, 1.2 ms | `Graphs/wear/Contact Wear on Handled High Spots Sample` |
| `wear/03_fretting_marks_around_a_joint` | B | Wear / Fretting Marks around a Joint | `cgd.glslstudies.wear.fretting_marks_around_a_joint` | 102.32 | Cheap, 0.5 ms | `Graphs/wear/Fretting Marks around a Joint Sample` |
| `wear/04_pitting_corrosion` | B | Wear / Pitting Corrosion | `cgd.glslstudies.wear.pitting_corrosion` | 92.46 | Medium, 3.4 ms | `Graphs/wear/Pitting Corrosion Sample` |
| `wear/05_copper_verdigris_runoff` | B | Wear / Copper Verdigris Runoff | `cgd.glslstudies.wear.copper_verdigris_runoff` | 100.10 | Cheap, 0.9 ms | `Graphs/wear/Copper Verdigris Runoff Sample` |
| `wear/06_salt_efflorescence_on_masonry` | B | Wear / Salt Efflorescence on Masonry | `cgd.glslstudies.wear.salt_efflorescence_on_masonry` | inf | Cheap, 0.5 ms | `Graphs/wear/Salt Efflorescence on Masonry Sample` |
| `wear/07_hard_water_rings` | B | Wear / Hard Water Rings | `cgd.glslstudies.wear.hard_water_rings` | 90.65 | Cheap, 0.7 ms | `Graphs/wear/Hard Water Rings Sample` |
| `wear/08_greasy_fingerprint_ridges` | B | Wear / Greasy Fingerprint Ridges | `cgd.glslstudies.wear.greasy_fingerprint_ridges` | 102.32 | Cheap, 0.9 ms | `Graphs/wear/Greasy Fingerprint Ridges Sample` |
| `wear/09_rain_cleaned_tracks_through_dust` | B | Wear / Rain Cleaned Tracks through Dust | `cgd.glslstudies.wear.rain_cleaned_tracks_through_dust` | inf | Cheap, 0.9 ms | `Graphs/wear/Rain Cleaned Tracks through Dust Sample` |
| `wear/10_soot_spreading_above_a_vent` | B | Wear / Soot Spreading above a Vent | `cgd.glslstudies.wear.soot_spreading_above_a_vent` | 60.25 | Cheap, 0.7 ms | `Graphs/wear/Soot Spreading above a Vent Sample` |
| `wear/11_lint_trapped_along_a_seam` | B | Wear / Lint Trapped along a Seam | `cgd.glslstudies.wear.lint_trapped_along_a_seam` | 45.94 | Medium, 3.2 ms | `Graphs/wear/Lint Trapped along a Seam Sample` |
| `wear/12_rust_spread` | B | Wear / Rust Spread | `cgd.glslstudies.wear.rust_spread` | 49.25 | Medium, 1.1 ms | `Graphs/wear/Rust Spread Sample` |
| `wear/13_lichen_growth` | B | Wear / Lichen Growth | `cgd.glslstudies.wear.lichen_growth` | 87.22 | Medium, 1.4 ms | `Graphs/wear/Lichen Growth Sample` |
| `wear/14_melting` | B | Wear / Melting | `cgd.glslstudies.wear.melting` | 55.84 | Medium, 2.6 ms | `Graphs/wear/Melting Sample` |
| `wear/15_charring_front` | B | Wear / Charring Front | `cgd.glslstudies.wear.charring_front` | 54.41 | Medium, 1.6 ms | `Graphs/wear/Charring Front Sample` |
| `wear/16_water_staining` | B | Wear / Water Staining | `cgd.glslstudies.wear.water_staining` | 54.85 | Cheap, 0.9 ms | `Graphs/wear/Water Staining Sample` |
| `mechanical/01_mating_screw_threads` | B | Mechanical / Mating Screw Threads | `cgd.glslstudies.mechanical.mating_screw_threads` | 84.28 | Medium, 3.1 ms | `Graphs/mechanical/Mating Screw Threads Sample` |
| `mechanical/02_involute_gear_pair` | B | Mechanical / Involute Gear Pair | `cgd.glslstudies.mechanical.involute_gear_pair` | 82.17 | Heavy, 8.5 ms | `Graphs/mechanical/Involute Gear Pair Sample` |
| `mechanical/03_ratchet_and_pawl` | B | Mechanical / Ratchet and Pawl | `cgd.glslstudies.mechanical.ratchet_and_pawl` | 91.65 | Heavy, 6.1 ms | `Graphs/mechanical/Ratchet and Pawl Sample` |
| `mechanical/04_roller_chain_links` | B | Mechanical / Roller Chain Links | `cgd.glslstudies.mechanical.roller_chain_links` | 75.43 | Heavy, 10.5 ms | `Graphs/mechanical/Roller Chain Links Sample` |
| `mechanical/05_toothed_timing_belt` | B | Mechanical / Toothed Timing Belt | `cgd.glslstudies.mechanical.toothed_timing_belt` | 66.46 | Heavy, 6.1 ms | `Graphs/mechanical/Toothed Timing Belt Sample` |
| `mechanical/06_closed_end_compression_spring` | B | Mechanical / Closed End Compression Spring | `cgd.glslstudies.mechanical.closed_end_compression_spring` | 85.85 | Medium, 3.5 ms | `Graphs/mechanical/Closed End Compression Spring Sample` |
| `mechanical/07_caged_ball_bearing` | B | Mechanical / Caged Ball Bearing | `cgd.glslstudies.mechanical.caged_ball_bearing` | 76.36 | Medium, 3.9 ms | `Graphs/mechanical/Caged Ball Bearing Sample` |
| `mechanical/08_universal_joint` | B | Mechanical / Universal Joint | `cgd.glslstudies.mechanical.universal_joint` | 86.44 | Heavy, 6.2 ms | `Graphs/mechanical/Universal Joint Sample` |
| `mechanical/09_telescoping_tube_with_collar` | B | Mechanical / Telescoping Tube with Collar | `cgd.glslstudies.mechanical.telescoping_tube_with_collar` | 104.08 | Medium, 3.0 ms | `Graphs/mechanical/Telescoping Tube with Collar Sample` |
| `mechanical/10_cam_and_follower` | B | Mechanical / Cam and Follower | `cgd.glslstudies.mechanical.cam_and_follower` | 88.06 | Heavy, 7.3 ms | `Graphs/mechanical/Cam and Follower Sample` |
| `mechanical/11_interleaved_hinge_knuckles` | B | Mechanical / Interleaved Hinge Knuckles | `cgd.glslstudies.mechanical.interleaved_hinge_knuckles` | 64.93 | Heavy, 7.0 ms | `Graphs/mechanical/Interleaved Hinge Knuckles Sample` |
| `ice/01_ribbed_icicle_growth` | B | Ice / Ribbed Icicle Growth | `cgd.glslstudies.ice.ribbed_icicle_growth` | 58.10 | Cheap, 0.9 ms | `Graphs/ice/Ribbed Icicle Growth Sample` |
| `ice/02_windward_rime_accretion` | B | Ice / Windward Rime Accretion | `cgd.glslstudies.ice.windward_rime_accretion` | 51.57 | Heavy, 4.6 ms | `Graphs/ice/Windward Rime Accretion Sample` |
| `ice/03_clear_glaze_around_a_wire` | B | Ice / Clear Glaze around a Wire | `cgd.glslstudies.ice.clear_glaze_around_a_wire` | 57.93 | Cheap, 0.4 ms | `Graphs/ice/Clear Glaze around a Wire Sample` |
| `ice/04_needle_ice_lifting_soil` | B | Ice / Needle Ice Lifting Soil | `cgd.glslstudies.ice.needle_ice_lifting_soil` | 47.31 | Heavy, 20.4 ms | `Graphs/ice/Needle Ice Lifting Soil Sample` |
| `ice/05_buried_ice_lenses` | B | Ice / Buried Ice Lenses | `cgd.glslstudies.ice.buried_ice_lenses` | 45.11 | Medium, 2.7 ms | `Graphs/ice/Buried Ice Lenses Sample` |
| `ice/07_snowmelt_sun_cups` | B | Ice / Snowmelt Sun Cups | `cgd.glslstudies.ice.snowmelt_sun_cups` | 52.77 | Heavy, 5.1 ms | `Graphs/ice/Snowmelt Sun Cups Sample` |
| `ice/08_penitente_spikes` | B | Ice / Penitente Spikes | `cgd.glslstudies.ice.penitente_spikes` | 44.63 | Heavy, 7.8 ms | `Graphs/ice/Penitente Spikes Sample` |
| `ice/09_refrozen_granular_crust` | B | Ice / Refrozen Granular Crust | `cgd.glslstudies.ice.refrozen_granular_crust` | 41.98 | Heavy, 33.1 ms | `Graphs/ice/Refrozen Granular Crust Sample` |
| `ice/10_compressed_footprint_with_displaced_snow` | B | Ice / Compressed Footprint with Displaced Snow | `cgd.glslstudies.ice.compressed_footprint_with_displaced_snow` | 47.43 | Heavy, 37.7 ms | `Graphs/ice/Compressed Footprint with Displaced Snow Sample` |
| `ice/11_meltwater_channels_incised_into_ice` | B | Ice / Meltwater Channels Incised into Ice | `cgd.glslstudies.ice.meltwater_channels_incised_into_ice` | 49.74 | Heavy, 15.3 ms | `Graphs/ice/Meltwater Channels Incised into Ice Sample` |
<!-- studies:end -->

Parity is PSNR against the upstream GLSL (gate 40 dB, `inf` = bit-identical): raw Height for Tier A, the
whole picture (RGB) for Tier B. Cost is the sample
graph's full-screen forward pass at 1920 x 1080 minus plain URP Lit: Cheap under 1 ms, Medium 1 to 4 ms, Heavy
above 4 ms. Timings repeat within about 10 %, so a study near a band edge can change band between runs.

Provider keys never change once shipped: graphs reference nodes by key.

## Requirements

- Unity 6000.5 with URP 17.5 / Shader Graph 17.5 (reflected HLSL nodes are new in 17.5).
- Authoring only: Python 3 (standard library), Git, and Chrome or Edge for parity references.

## Using the nodes

In any Shader Graph, search **GLSL Studies**. Each node takes UV (UV0 by default), a Scale, the study's own
parameters as sliders with upstream defaults (clamped in code to upstream's supported range), and outputs
Height, a tangent-space Normal and the study's masks. Values are linear with no tonemap or dither.

Every node documents in its tooltip what it covers and what it leaves out. Three hosting conventions recur:

- **Height studies** (most of Sculpt, Brocade, Citrus, Leather...) evaluate at `uv * Scale`.
- **3D studies** are sampled on a plane or section through the volume (`Slice`, `Grind Depth`, `Section Angle`
  inputs), or on an unwrapped wall (Wax, Coiling). Centred subjects use `(uv - 0.5) * Scale`.
- **Stock operators** (Sculpt 13 to 19 and 21 to 28: chisel, trim, fracture, weld, peel, edge finish, pockets,
  inlays...) run on a flat slab with a built-in layout and output `Height = -distance` at the stock surface.
  That is a first-order displacement: levels are exact, vertical walls come out at about 45 degrees, and there
  are no undercuts. Sculpt 21 to 28 also take the raw operator inputs behind a static toggle.

**Sample materials are tunable in the Inspector.** Every sample graph exposes the study node's inputs as
material properties: ranged parameters as sliders, the rest as floats. Tier B colour parameters (inputs named
`c_...`) are Colour properties with a picker; other vector inputs, including Tier A colour inputs that take the
study's raw sRGB numbers, are vectors.
Smoothness and Metallic are exposed too where the study does not drive them. Reference names are `_` plus the
parameter name without its `p_`/`c_` prefix (`_Scale`, `_NormalStrength`, `_BarkColor`), and `_GSSmoothness` / `_GSMetallic` for the blocks. Defaults are
the sample's values, so an untouched material looks exactly as before. Not exposed: `UV` (mesh UV0) and static
toggles such as **Live Edge And Needle**, which are compile-time switches; set those on the node. Baking still
uses the sample spec and `-gsSet` values, not a material's edited properties.

**Check the cost column before using a node live.** Heavy nodes cost from 4 ms to over 100 ms of GPU time per
1080p frame (Jointed Insect Antenna, Coral, Suction Cup and Pine Cone lead). Bake them for anything real-time (see Baking).

Notes on the three pilot nodes:

- **Terrace** terraces a ramp along U (`Base Height + Slope * p.x`); its masks (tread, riser, bund, foot,
  rows, gully, level ID) are for tinting. Normals are finite differences of the height (`Normal Step`).
- **Leather Grain** is the grain layer of the leather study in world units of `uv * Scale`. The tooling layer
  (swivel cuts, stamps, creases) needs caller-supplied distance fields and is not on the node yet.
- **Stockinette Knit** is the knit pattern extracted from the study's `main()`. `Color` is the study's own
  lit colour, `Albedo` the yarn dye, plus Height, Normal and Yarn Coverage. Turn on **Live Edge And Needle**
  for upstream's framing (live course on a needle). `Filter Width` 0 uses `fwidth`, so connect it in the
  fragment stage. It is expensive: bake it for standalone headsets.

### Tier B nodes (flat patterns)

The Textiles, Plants, Print, Animal, Wear, Mechanical and Ice collections are complete upstream fragment
shaders, not function libraries. Their nodes are in **image form**: the node runs the study's whole `main()`
with UV 0..1 mapped onto the study's frame.

- **Color** is the study's own picture converted to linear. It is already lit by the study, and it keeps the
  study's vignette and dither, so in a Lit graph it is lit twice. Use it as Base Color for a quick result, or
  as Emission in an Unlit look.
- **Height** is the picture's luminance and **Normal** is derived from that height with screen-space
  derivatives (no extra evaluation of the study). Both are approximations: a dark thread reads as a groove.
  `Normal Strength` scales the slope.
- **Scale** zooms about the frame centre. Nothing is tileable: outside 0..1 the study simply continues.
- **Resolution** is the frame size the study believes it renders at, which sets its own edge filtering.
  0 derives it from the pixel footprint, so connect the node in the fragment stage.
- **Time** appears on studies that animate, with **Time Speed**: the study runs at
  `Time + Time Speed * seconds` (0, the default, holds the frame at Time). **Open**, **Dilation** or
  **Pressure** appear on the studies that declare those upstream uniforms.
- **Study parameters**: 4 to 9 hand-picked inputs per study for its colours and structure (Birch Bark: Bark
  Colour, Lenticel Rows, Lenticel Length, Scar Colour...). Each is a number or colour inside the upstream code,
  listed in `Tools~/transpiler/params/<collection>.json` with the exact upstream text it sits in. Sync replaces
  it with a global that starts at the upstream value, so the defaults render exactly as upstream (parity is
  unaffected). Colour inputs are linear like every Shader Graph colour; the node converts them to the study's
  sRGB. If an upstream change moves the text, Sync fails and names the parameter.

`python Tools~/graphs/make_pattern_nodes.py` scaffolds this wrapper and a sample spec for every standalone
study in `studies.json` that has none. It never overwrites a wrapper: once written, a wrapper is a hand-owned
file, and the way to improve one is to extract the pattern from `main()` by hand, as the Stockinette pilot does
(true height, yarn albedo, coverage).

To add or change study parameters: edit `Tools~/transpiler/params/<collection>.json` (format in
`Tools~/transpiler/params.py`), check it with `python Tools~/transpiler/params.py <collection>`, then run
`sync.py`, `python Tools~/graphs/make_param_inputs.py` (adds the inputs to the wrappers; idempotent) and
`make_sample_graphs.py`.

## Scene shaders (Tier C, raymarched studies)

72 raymarched studies ship as URP shaders under `Shaders/Scenes/<collection>/`, named
**GLSL Studies/Scenes/<Collection>/<Study>** (Metals, Foams, Urban, Electronics, Granular, Thermal, Fungi Marine,
Deformation, Food, and three from VFX Palette and Liquids). Put one on a cube:

- The study is marched along the Unity camera's ray in the cube's object space and cropped to the unit cube,
  so the cube is a window onto the study. Only the mesh's back faces are drawn, so the camera can be inside.
- The hit writes depth (`SV_Depth`), so the study sorts against opaque geometry in both directions. A
  `DepthOnly` pass puts it in the depth prepass too; there is no shadow-caster pass.
- **Study Units Per Object Unit** and **Study Position At Object Centre** place the study in the cube
  (defaults 4 and (0, 1, 0): a 4-unit window whose floor is a quarter of the way up).
- **Quality** scales the step count of every march loop: High is upstream's budget, Medium 70 %, Low 40 %.
- **Open**, **Light Mode** and **Time Scale** are the study's own controls. **Draw Study Backdrop** keeps
  the pixels where the study hits nothing instead of discarding them.

The picture is the study's own: its lights, tonemap and dither are untouched and only converted to linear.
Lighting from the URP main light (FR-17) and linear HDR output (FR-18) are not done; both need per-study
edits to bespoke shading code. Single-pass instanced stereo is wired in with the URP macros but has not been
run on a headset.

**Compile time.** A raymarched study inlines into one very large fragment program. DXC compiles one in
seconds, FXC takes up to two minutes, and for 21 studies FXC does not finish at all. The scene shaders
therefore use `#pragma use_dxc d3d11`. In Unity 6.5 `d3d11` is the one shader platform for both
Direct3D 11 and 12; `d3d12` and `dx12` are logged as "Unrecognized platform for #pragma use_dxc" and the
shader silently compiles with FXC. The 21 studies in `scenes_no_fxc` (`studies.json`) only compile with DXC.
Behaviour on a Direct3D 11 device (where Unity's docs say DXC is not supported) has not been tested.

How it is built: Sync gives every standalone study whose `main()` declares `ro` and `rd` a second entry,
`<prefix>sceneImage(ro, rd, fragCoord, resolution, time, out color, out hitT, out hit)`. It overrides the
study's camera ray right after the study sets it, and reports the study's own `t` and `hit` (or `t < tMax`).
With the override off the function is upstream's `main()` unchanged, so parity still holds.
`python Tools~/scenes/make_scene_shaders.py` scaffolds a shader for each study listed under `scenes` in
`studies.json`; like the node wrappers, a scaffolded shader is hand-owned afterwards.
`GlslStudiesSceneCheck.Render(filter, outDir)` renders scene shaders on a cube with one object pushed into
the proxy and one in front of it, as a depth-compositing check (batch: `-executeMethod
ConfusedGameDev.GlslStudies.Editor.GlslStudiesSceneCheck.RenderBatch -gsOut DIR -gsFilter NAME`; output and
`costs.tsv` go to `Tools~/scenes/out`, git-ignored). Last run (2026-12-02): 71 of 72 composite correctly, the
post covering the study and the sphere cut where it enters it. Not checked: **Acorn Barnacle Cluster**, which
hung the GPU (d3d12 device removed) and took the Editor down, even with the check's tiled drawing. Run that
study only in a throwaway batch process until it is understood: a GPU reset affects every application using
the GPU, including other open Editors.

The hit distance reported to the host is the float that scales the ray direction in the study's `main()`
(`ro + rd * dist`), or a float named `t` when the march happens in a helper. Deep Water Swell and Candle Flame
use `t` for time; before this rule Deep Water Swell drew nothing and the candle wrote a wrong depth.

Known limitation: pixels where the ray hits no solid surface are discarded (unless **Draw Study Backdrop** is
on), so effects that live in the air in front of the study's geometry are lost. The candle flame does not show
on the proxy, and the plasma and arc studies (Jacob's Ladder, Corona Discharge, Welding Arc) lose whatever is
not in front of a surface. Keeping them needs a blended pass for misses, which is not built.

Not covered yet: 55 studies get the ray hook but no depth (Fur, Fibres, Leaves, most of VFX Palette), and
about 100 build their ray inside a helper function (Skin, Ceramics, Optics, Terrain, Construction, Minerals).

## Showcase

The **GLSL Studies Showcase** sample has one gallery scene per collection: every study on a preview mesh, with
its name, tier and cost on the stand, two lights and a fly camera. Import it from Package Manager >
ConfusedGameDev Library > **Samples**. The scenes land in `Assets/Samples/ConfusedGameDev Library/<version>/`.

- **Moving around:** in Play mode, hold the right mouse button to look, WASD to move, Q/E for down/up, Shift to
  go faster.
- **Cost guard:** plain studies are always live. Heavy studies and Tier C scenes show a grey placeholder until
  they are near the camera: the 3 nearest Heavy studies and the nearest Tier C study within 3.5 m in front of the
  camera go live, in Edit and Play mode. Tier C materials are at Low quality. The barnacle study is manual: tick
  **Force Live** on its plinth (it has reset the GPU before).
- **Mesh per study:** the `display` field of the sample spec (`Tools~/graphs/samples/<collection>/<study>.json`)
  picks `object` (ball on a pedestal), `slab`, `disc` or `cylinder`; Tier C studies are on a cube.

Authoring: **Tools > ConfusedGameDev > GLSL Studies > Generate Showcase Scenes** rebuilds the galleries in
`Assets/GlslStudiesShowcase` (outside the package, editable) and copies them with their `.meta` files into
`Samples~/GLSL Studies Showcase`. **Copy Showcase To Package Sample** repeats only the copy, after hand edits.
The galleries stay outside the package folder because the package ships everything under its root: copies with
the same GUIDs in the package and in an imported sample would collide. Re-generating keeps the Tier C materials
in `Materials/` and their edits; the scenes themselves are rebuilt.

## Baking

**Tools > ConfusedGameDev > GLSL Studies > Bake Selected Studies (2K)** bakes the studies behind the selected
node files, sample graphs or sample materials. From code or the command line:

```csharp
GlslStudiesBake.Bake("sculpt/05_hammered", size: 2048);           // or any unique part: "hammered"
```

```sh
Unity -batchmode -projectPath <project> -executeMethod ConfusedGameDev.GlslStudies.Editor.GlslStudiesBake.BakeBatch       -gsStudies sculpt/05_hammered,materials/15_leather -gsSize 2048 [-gsOut Assets/GlslStudiesBaked] [-gsSet scale=2]
```

`-gsStudies all` bakes every study that has a node. Sizes are powers of two from 64 to 4096. Each bake writes,
under `<out>/<collection>/<Node name>/`:

| File | Content |
| --- | --- |
| `<name>_Albedo.png` | sRGB base colour, only when the sample wires a study output to Base Color |
| `<name>_Normal.png` | tangent-space normal, imported as a normal map |
| `<name>_Height.png` | 16-bit height, normalised to the range found (the range is in the bake note) |
| `<name>_Mask.png` | R metallic, G occlusion, B the study's first free mask, A smoothness |
| `<name> Baked.mat` | stock URP Lit material: albedo, normal, and the mask map when it carries surface values |
| `<name> Bake.json` | bake note: size, height range, mask channel meaning |

The bake evaluates the node's exported function with the node defaults, then the sample graph's input values,
then `-gsSet` overrides, and follows the sample graph's wiring, so the baked material is the textured twin of
the sample material. It renders in 256-pixel tiles, so a heavy study never issues one long draw. The height map
is written but not wired to parallax, which keeps the material at four texture samples or fewer. Baked maps
are not tileable. The Terrace and Leather samples colour their masks with a look function that the bake does
not run, so those two bake without an albedo map.

The sample graphs tint the masks with `Graphs/GlslStudiesSampleLooks.hlsl`; copy and change those freely.

## Layout

```
01.Scripts/GlslStudies/
  Runtime/            ConfusedGameDev.GlslStudies (asmdef)
  Editor/             ConfusedGameDev.GlslStudies.Editor: Sync menu, Bake, cost rating, batch render / parity entry points
  Tools~/transpiler/  glsl2hlsl.py (transpiler), sync.py (driver), studies.json (what to generate)
  Tools~/graphs/      make_sample_graphs.py (sample Lit graphs from Shader Graph's Lit Basic template),
                      make_pattern_nodes.py (scaffolds Tier B wrappers and sample specs)
  Tools~/scenes/      make_scene_shaders.py (scaffolds Tier C scene shaders)
  Tools~/docs/        make_readme_table.py (regenerates the study table below and ParityReport.md)
  Tools~/graphs/samples/<collection>/<study>.json   sample graph spec per study (wires, block constants)
  Tools~/parity/      parity.py, probes/<collection>/<study>.glsl (parity harness), ParityReport.md (last run)
  Tools~/check/       hlsl_check.py (offline fxc compile check of generated files, nodes and probes)
  Upstream~/          glsl-studies, pinned git submodule (authoring only)
  Third Party Notices.md
02.Graphics/GlslStudies/
  Shaders/Compat/     GlslCompat.hlsl (glsl_mod, diagonal matN)
  Shaders/Generated/  <collection>/<study>.hlsl, manifest.json, SyncReport.md (transpiler output, never edit)
  Shaders/Nodes/      <collection>/<study>.Node.hlsl reflected wrappers (hand-written)
  Shaders/Scenes/     <collection>/<study>.shader Tier C scene shaders, GlslStudiesScene.hlsl (ray, depth helpers)
  Graphs/             sample URP Lit graphs and materials
  GlslStudiesCosts.json   cost rating per provider key (Tools > ConfusedGameDev > GLSL Studies > Rate Sample Costs)
99.Testing/GlslStudies/Parity/   parity shaders and probe HLSL (generated by parity.py)
Samples~/GLSL Studies Showcase/   showcase sample (copied from Assets/GlslStudiesShowcase by the generator)
```

`Tools~` and `Upstream~` end in `~`, so Unity ignores them and they cost nothing in a consuming project.

## Authoring workflow

```sh
git submodule update --init                                   # fetch Upstream~
git -C "Assets/ConfusedGameDevLibrary/01.Scripts/GlslStudies/Upstream~" pull origin main   # move the pin
python Tools~/transpiler/sync.py            # or Tools > ConfusedGameDev > GLSL Studies > Sync From Upstream
python Tools~/transpiler/sync.py --check    # CI: fail if generated files are stale
python Tools~/transpiler/sync.py --survey   # how many upstream studies convert, grouped by failure reason
```

Sync rewrites `Shaders/Generated` only (FR-6) and writes `SyncReport.md` listing new, changed and removed
upstream studies since the last sync. To add a study:

1. Put its key in `studies.json` and Sync.
2. Write `Shaders/Nodes/<collection>/<study>.Node.hlsl` (hand-written, never touched by Sync).
3. Write `Tools~/parity/probes/<collection>/<study>.glsl`: a GLSL `main()` that calls the same upstream function
   and writes Height to R. Every file in that folder is a parity case gated on R.
4. Write `Tools~/graphs/samples/<collection>/<study>.json` and run `python Tools~/graphs/make_sample_graphs.py`
   (after Unity has imported the node, so its `.meta` exists). It also exposes the node inputs as material
   properties.
5. `python Tools~/check/hlsl_check.py <study>` (fxc, seconds), then parity, then Rate Sample Costs.
6. `python Tools~/docs/make_readme_table.py` to refresh the table in this file.

For a Tier B study, steps 2 to 4 are one command: `python Tools~/graphs/make_pattern_nodes.py`, then
`make_sample_graphs.py`. Its parity case is automatic: every standalone study in `studies.json` is rendered
whole and gated on RGB.

### Transpiler

`glsl2hlsl.py` parses GLSL into an AST, type-checks every expression, and emits HLSL. It stops with file and
line on anything it cannot convert (FR-5). The conversion rules are the PRD's: `vecN`→`floatN`, scalar
constructors become casts, `mix/fract/inversesqrt/atan(y,x)`→`lerp/frac/rsqrt/atan2`, `mod`→`glsl_mod`
(floored), matrices keep upstream constructor order and products swap (`M*v`→`mul(v, M)`,
`A*B`→`mul(B, A)`), struct constructors become `make_<Struct>()`, globals become `static`, vector `==`/`!=`
become `all()`/`any()`, `[loop]` on loops that `break`, uninitialised locals are zeroed, and names that
clash with HLSL keywords or Unity macros get a `_g` suffix. Every top-level symbol is prefixed
(`gs_<collection>_` for shared files, `gs_<collection>_<study>_` for studies) so any number of studies
compile in one shader (FR-7). Standalone studies get a `<prefix>mainImage(fragCoord, resolution, time, out color)`
entry. Dependencies are resolved from the names a file actually uses: common first, then `00_fibre`, then any
other module (FR-2). Ternaries and `&&`/`||` with side effects are refused, because HLSL evaluates both sides.

Added for Tier A: array sizes given by a `const int`, `a = T[n](...)` assignments, `matN(int)`, macros with a
replacement list (object-like, function-like and the `#ifndef X / #define X v / #endif` default), struct `==`
(a generated `eq_<Struct>`), and `v[i] = x` with a run-time index (`glsl_setc`). Three rules exist only because
of how HLSL compiles: a for-loop variable leaks into the enclosing scope in fxc, so a later local of the same
name is renamed; an array read inside a ternary branch clamps its index, because HLSL evaluates both branches;
and studies listed under `precise` in `studies.json` declare their hash results `precise` (see Parity).

Coverage at upstream `913ad1c`: **387 of 430** lib studies convert. The rest are Tier D scenes
(volumes/interfaces that rely on a shared renderer), side-effecting ternaries and `&&`/`||` (refused on
purpose), and bare `#define` switches.

### Parity

```sh
python Tools~/parity/parity.py all --unity "<Editor>/Unity.exe"      # batch mode, project closed
python Tools~/parity/parity.py all-live                              # through the Editor that has the project open
python Tools~/parity/parity.py all-live --only sculpt_05,leather     # some cases only
```

References are rendered from the original GLSL in headless Chrome (WebGL2) and the transpiled HLSL in Unity,
both at 512 x 512, then compared by PSNR. `all-live` needs the Unity CLI (`unity`) and the Pipeline package.
The last full run is in `Tools~/parity/ParityReport.md` (210 cases: 196 pass, 14 known exceptions). The Tier A and B part:
**138 of 138 cases pass the 40 dB gate** (47 Tier A
node probes on raw Height, as the PRD specifies, and 91 Tier B studies on RGB). 33 are bit-identical; the
lowest are Pomegranate Arils 41.9, Refrozen Crust 42.0, Stem Prickles 42.2 and Kelp 42.3 dB.

One study in the Tier B collections is left out: `ice/06_pancake_ice_with_raised_rims` renders through a camera
ray (Tier C by the PRD's definition) and the texture on its floes is the rounding noise of a screen-space
derivative, which no two compilers reproduce (36.8 dB). Four more needed `precise` to pass (Bud Scales,
Aerial Roots, Birch Bark, Lichen Growth: 34 to 39 dB without it, 60 to 92 dB with it).

**Scene studies (Tier C): 58 of 72 pass** on RGB, rendered through each study's own camera (the parity
shader calls the unmodified `main()` path), compiled with DXC as shipped. Seven of the 58 needed `precise`:
Silicon Wafer 34.8 to 63.8 dB, Crumpled Foil 34.8 to 81.6, Pumice 33.5 to 64.1, Physarum 26.2 to 45.9, and
Dry Sand, Wet Sand and Wet Asphalt from 37 to 38 dB up to 40.6 to 41.3. The 14 that fail are 22.7 to 39.9 dB
with and without `precise`: Miura Ori, Emulsion Droplets, Rock Candy, Barnacles, Sea Anemone, Shingle,
Coffee Grounds, Chrome Blistering, Pahoehoe, Ember Cracks, Asphalt, Road Paint Beads, Lime Plaster and
Exposed Aggregate. They are not diagnosed yet and are accepted for now as known exceptions:
`parity_known_fail` in `studies.json` lists them, and `parity.py compare` reports them as `known` without
failing the run (to be revisited). The reference side goes through ANGLE and FXC, so DXC is a
further source of rounding drift: Emulsion Droplets is 66.3 dB under FXC and 22.7 dB under DXC, Rock Candy
65.2 and 39.9, and the other way round Soil Horizon only compiles with DXC (44.7 dB).

Two things decide whether a hashed study matches, and both are easy to get wrong:

- **Same GPU on both sides.** On a dual-GPU laptop Chrome picks the integrated GPU and Unity the discrete
  one. The harness passes `--force_high_performance_gpu` and prints the renderer it got. Fracture went from
  30 dB to 71 dB with that alone.
- **`precise` hashes.** The studies' hashes are chaotic in the last bit, and D3D lets the driver refactor
  float maths (fuse a multiply-add) differently in each shader. Where a whole feature hinges on one hash
  (a clay strip, a dew drop) the study is listed under `precise` in `studies.json`, and Sync declares its hash
  results `precise`. Clay Strips went from 21 dB to 82 dB. It is opt-in because the WebGL side is refactored
  too: turning it on everywhere made Hull Panels (bit-identical without it) drop to 21 dB.

Mask channels (G, B) are reported, not gated. Several sit at 20 to 40 dB where an ID or order hash differs on a
fraction of a percent of pixels (Hammered, Facet Noise, Opal).

## Answers from the pilot

- **Struct ports.** Shader Graph 17.5's reflection does accept struct parameters, via `sg:External` (see the
  `ShaderFunctionReflectionStructExample.hlsl` sample in the Shader Graph package). The nodes still flatten to
  scalar and vector ports, which keeps them usable without companion struct nodes.
- **Hint syntax.** Ports use `sg:DisplayName`, `sg:Range`, `sg:Default`, `sg:Static`, `sg:Color`; UV inputs use
  `<UV/>` with `<Default>UV0</Default>`.
