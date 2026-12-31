# phone-kit 0.3.0, stuck phone and color fix

An unofficial fix for [phone-kit](https://github.com/dazacode/phone-kit) 0.3.0 by dazacode. It changes one file, `scripts/phone_kit_runtime.luau`.

**What it fixes**

- The phone could stay stuck after you put it away, with some buttons dead ([issue 5](https://github.com/dazacode/phone-kit/issues/5)). The controls now come back within two seconds.
- An app could open but ignore the controller when Windows lists another one first. Buttons are now read through the game too.
- Hold B or Esc for a little over a second to close an app, even if its page stops responding.
- Apps looked washed out on Tequila. Their screen now uses the same color format as the phone's own ([pull request 9](https://github.com/dazacode/phone-kit/pull/9)).

**Install**

1. Install phone-kit 0.3.0 first.
2. Close the game.
3. Copy the `scripts` folder over the one next to the game's program, and replace the file when asked.

**Only for phone-kit 0.3.0.** When a newer phone-kit comes out, install it as usual: it replaces this file.

To go back, reinstall phone-kit 0.3.0.

phone-kit is (c) 2026 dazacode, MIT or Apache-2.0. The wait before closing and the time limit follow an idea from korpsicle's [pull request 2](https://github.com/dazacode/phone-kit/pull/2), and reading buttons through the game follows Swoy's [pull request 7](https://github.com/dazacode/phone-kit/pull/7). These changes are by JGtm, under the MIT license (see `LICENSE-MIT`).
