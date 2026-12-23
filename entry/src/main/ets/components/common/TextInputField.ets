@ComponentV2
export struct TextInputField {
  @Param fieldLabel: string = '';
  @Param fieldPlaceholder: string = '请输入内容';
  @Param inputValue: string = '';
  @Param inputType: InputType = InputType.Normal;
  @Param fieldError: string = '';
  @Param isRequired: boolean = false;
  @Param isDisabled: boolean = false;
  @Param maxInputLength: number = 100;
  @Param isMultiline: boolean = false;
  @Param textRows: number = 1;

  @Param @Require onTextChange?: (value: string) => void;
  @Param @Require onConfirm?: () => void;

  @Local private isFocused: boolean = false;

  build() {
    Column({ space: 4 }) {
      if (this.fieldLabel) {
        Row() {
          Text(this.fieldLabel)
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'))
            .fontWeight(FontWeight.Medium)

          if (this.isRequired) {
            Text('*')
              .fontSize(14)
              .fontColor($r('app.color.error_color'))
              .margin({ left: 2 })
          }
        }
        .width('100%')
        .justifyContent(FlexAlign.Start)
      }

      if (this.isMultiline) {
        TextArea({
          text: this.inputValue,
          placeholder: this.fieldPlaceholder
        })
          .width('100%')
          .height(this.textRows * 24)
          .backgroundColor(this.isDisabled ? $r('app.color.background_secondary') : $r('app.color.background_primary'))
          .border({
            width: 1,
            color: this.getBorderColor(),
            radius: 8
          })
          .padding(8)
          .fontSize(16)
          .fontColor($r('app.color.text_primary'))
          .maxLength(this.maxInputLength)
          .enabled(!this.isDisabled)
          .onChange((value: string) => {
            this.onTextChange(value);
          })
          .onFocus(() => {
            this.isFocused = true;
          })
          .onBlur(() => {
            this.isFocused = false;
          })
      } else {
        TextInput({
          text: this.inputValue,
          placeholder: this.fieldPlaceholder
        })
          .width('100%')
          .height(40)
          .backgroundColor(this.isDisabled ? $r('app.color.background_secondary') : $r('app.color.background_primary'))
          .border({
            width: 1,
            color: this.getBorderColor(),
            radius: 8
          })
          .padding({ left: 12, right: 12 })
          .fontSize(16)
          .fontColor($r('app.color.text_primary'))
          .type(this.inputType)
          .maxLength(this.maxInputLength)
          .enabled(!this.isDisabled)
          .onChange((value: string) => {
            if (this.onTextChange) {
              this.onTextChange(value);
            }
          })
          .onSubmit(() => {
            if (this.onConfirm) {
              this.onConfirm();
            }
          })
          .onFocus(() => {
            this.isFocused = true;
          })
          .onBlur(() => {
            this.isFocused = false;
          })
      }

      if (this.fieldError) {
        Text(this.fieldError)
          .fontSize(12)
          .fontColor($r('app.color.error_color'))
          .width('100%')
          .textAlign(TextAlign.Start)
          .margin({ top: 2 })
      }

      if (this.maxInputLength > 0) {
        Text(`${this.inputValue.length}/${this.maxInputLength}`)
          .fontSize(12)
          .fontColor(this.inputValue.length > this.maxInputLength ? $r('app.color.error_color') : $r('app.color.text_tertiary'))
          .width('100%')
          .textAlign(TextAlign.End)
          .margin({ top: 2 })
      }
    }
    .width('100%')
  }

  private getBorderColor(): ResourceColor {
    if (this.fieldError) {
      return $r('app.color.error_color');
    } else if (this.isFocused) {
      return $r('app.color.primary_color');
    } else if (this.isDisabled) {
      return $r('app.color.text_tertiary');
    } else {
      return $r('app.color.border_color');
    }
  }
}