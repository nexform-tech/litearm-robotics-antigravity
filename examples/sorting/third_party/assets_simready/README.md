# SimReady item archives

These ten NVIDIA SimReady food packages are the source for the MuJoCo item
models in `../../assets/items/`. Each archive keeps its original
`.metadata/LICENSE.txt`, which is Creative Commons Attribution 4.0
International (CC BY 4.0).

| Archive | Item |
| --- | --- |
| `food_prepared_bar_h01.zip` | Protein bar |
| `food_processed_boxedFood_a01.zip` | Chocolate tin |
| `food_processed_boxedFood_j01.zip` | Brownie box |
| `food_processed_cannedFood_h01(3).zip` | Pork can |
| `food_processed_cannedFood_l01.zip` | Tomato can |
| `food_beverage_boxedDrink_g01.zip` | Boxed drink |
| `food_produce_banana_o01.zip` | Banana |
| `food_produce_mango_k01.zip` | Mango |
| `food_produce_onion_c01.zip` | Onion |
| `food_produce_potato_m01.zip` | Potato |

`SHA256SUMS` records the archive hashes. Verify them with:

```bash
cd examples/sorting/third_party/assets_simready
sha256sum -c SHA256SUMS
```

The archives are redistributed unmodified. The MuJoCo models under
`../../assets/items/` are derived works; keep this attribution with them.
