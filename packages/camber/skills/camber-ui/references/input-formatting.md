# Input formatting

Format phone numbers, cards and money in a text field while people type.

## Usage

```dart
CTextField(
  label: 'Card number',
  inputFormatters: const [CMaskFormatter.card()],
  onChanged: (text) => card = text,
)
```

The field picks a matching keyboard. People can type, paste, delete and edit in the middle, and the cursor stays where they are.

## Ready-made patterns

- `CMaskFormatter.card()` writes `1234 5678 9012 3456`, and groups American Express cards their own way.
- `CMaskFormatter.expiry()` writes `09/28`. Typing `9` is enough for September.
- `CMaskFormatter.usPhone()` writes `(555) 123-4567`, and leaves out a pasted `+1`.

## Make your own pattern

`#` is a digit, `A` a letter and `*` either one. Everything else is added by itself. Put a backslash before one of these to add it as it is.

```dart
CTextField(
  label: 'Booking reference',
  textCapitalization: TextCapitalization.characters,
  inputFormatters: const [CMaskFormatter('AAA-####')],
)
```

## Read and check the text

The text of the field includes the pattern. `unmask` returns only what was typed, `isComplete` tells whether anything is missing, and `format` prepares the text to start with.

```dart
const phone = CMaskFormatter.usPhone();
```

```dart
CTextField(
  label: 'Phone',
  initialValue: phone.format('5551234567'),
  inputFormatters: const [phone],
  validator: (text) =>
      phone.isComplete(text ?? '') ? null : 'Enter all ten digits',
  onChanged: (text) => number = phone.unmask(text),
)
```

## Money

`parse` returns the amount, or `null` while the field is empty. Put the symbol in `prefixText` or `suffixText`.

```dart
const money = CCurrencyFormatter();
```

```dart
CTextField(
  label: 'Price',
  prefixText: r'$',
  initialValue: money.format(1250),
  inputFormatters: const [money],
  onChanged: (text) => price = money.parse(text),
)
```

Change the separators for other places, and use `decimals: 0` for currencies without them. Typing a comma or a point always starts the decimals, as some keyboards only have one of them.

```dart
const CCurrencyFormatter(groupSeparator: '.', decimalSeparator: ',')
```

To change a number in steps, use a [number field](number-field.md).

## Text set from outside

Formatters only run while people type. Use `format` for `initialValue` and for text you put in a controller.

## API

### CMaskFormatter

Writes text in a fixed pattern while the user types, such as a phone or card number.

Creates a formatter for a pattern, such as `##-##-##`.

| Parameter | Default | Description |
| --- | --- | --- |
| `mask`<br>`String` | **Required** | The pattern. `#` is a digit, `A` a letter and `*` either one. |

#### CMaskFormatter.card

A payment card in groups of four, or the way American Express does it.

#### CMaskFormatter.expiry

The month and year a card expires, such as `09/28`. Typing `9` is enough for September.

#### CMaskFormatter.usPhone

A phone number in the United States or Canada, such as `(555) 123-4567`.  Leaves out the country code of a pasted number.



### CCurrencyFormatter

Groups the thousands of an amount of money while the user types.

Creates a formatter. By default it writes `1,234.56`.

| Parameter | Default | Description |
| --- | --- | --- |
| `decimals`<br>`int` | `2` | How many digits there can be after the `decimalSeparator`. Use 0 for currencies without them, such as the yen. |
| `groupSeparator`<br>`String` | `','` | Between the thousands. Can be empty. |
| `decimalSeparator`<br>`String` | `'.'` | Before the decimals. |
| `allowNegative`<br>`bool` | `false` | Whether the amount can be below zero. |


