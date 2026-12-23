import { PersistenceV2, router } from '@kit.ArkUI';
import { AppConstants } from '../constants/AppConstants';

@Entry
@ComponentV2
struct Login {
  @Local storageData: AppConstants = PersistenceV2.connect(AppConstants, () => new AppConstants())!

  @Local isRegister: boolean = false; // 是否为注册模式
  @Local username: string = '';       // 用户名输入
  @Local password: string = '';       // 密码输入
  @Local confirmPassword: string = ''; // 确认密码（注册用）
  @Local loginMessage: string = '';   // 登录/注册消息提示

  // 生命周期函数
  aboutToAppear(): void {
    // 初始化时如果有存储的数据，可以在这里处理
    if (this.storageData.userNum && this.storageData.userPassword) {
      console.log('已保存的账户数量:', this.storageData.userNum.length);
    }
  }

  // 检查用户名是否已存在
  private checkUsernameExists(username: string): boolean {
    if (!this.storageData.userNum || this.storageData.userNum.length === 0) {
      return false;
    }
    return this.storageData.userNum.includes(username);
  }

  // 处理登录
  private handleLogin(): void {
    if (!this.username || !this.password) {
      this.loginMessage = '请输入用户名和密码';
      return;
    }

    if (!this.storageData.userNum || this.storageData.userNum.length === 0) {
      this.loginMessage = '账户不存在，请先注册';
      return;
    }

    // 查找用户索引
    const userIndex = this.storageData.userNum.indexOf(this.username);
    if (userIndex === -1) {
      this.loginMessage = '账户不存在';
      return;
    }

    // 验证密码
    if (this.storageData.userPassword[userIndex] !== this.password) {
      this.loginMessage = '密码错误';
      return;
    }

    this.loginMessage = '登录成功！';
    router.replace({
      url: 'pages/Index',
      params: {

      }
    });

    console.log('用户登录成功:', this.username);
  }

  // 处理注册
  private handleRegister(): void {
    if (!this.username || !this.password) {
      this.loginMessage = '请输入用户名和密码';
      return;
    }

    if (this.password !== this.confirmPassword) {
      this.loginMessage = '两次输入的密码不一致';
      return;
    }

    if (this.username.length < 3) {
      this.loginMessage = '用户名至少3个字符';
      return;
    }

    if (this.password.length < 6) {
      this.loginMessage = '密码至少6个字符';
      return;
    }

    // 检查用户名是否已存在
    if (this.checkUsernameExists(this.username)) {
      this.loginMessage = '用户名已存在';
      return;
    }

    // 保存新用户
    try {
      if (!this.storageData.userNum) {
        this.storageData.userNum = [];
      }
      if (!this.storageData.userPassword) {
        this.storageData.userPassword = [];
      }

      this.storageData.userNum.push(this.username);
      this.storageData.userPassword.push(this.password);

      this.loginMessage = '注册成功！请使用新账户登录';
      this.isRegister = false; // 切换到登录模式
      this.confirmPassword = ''; // 清空确认密码
      this.password = ''; // 清空密码

      console.log('新用户注册成功:', this.username);
    } catch (error) {
      this.loginMessage = '注册失败，请重试';
      console.error('注册失败:', error);
    }
  }

  // 清空输入和提示
  private clearInputs(): void {
    this.username = '';
    this.password = '';
    this.confirmPassword = '';
    this.loginMessage = '';
  }

  build() {
    Column({ space: 20 }) {
      // 标题
      Text(this.isRegister ? '用户注册' : '用户登录')
        .fontSize(30)
        .fontWeight(FontWeight.Bold)
        .margin({ top: 60, bottom: 30 })

      // 用户名输入
      Column({ space: 5 }) {
        Text('用户名')
          .fontSize(16)
          .fontColor(Color.Gray)
          .align(Alignment.Start)
          .width('90%')

        TextInput({ text: this.username, placeholder: '请输入用户名' })
          .width('90%')
          .height(50)
          .padding(10)
          .backgroundColor(Color.White)
          .borderRadius(8)
          .border({ width: 1, color: this.username ? Color.Blue : Color.Gray })
          .onChange((value: string) => {
            this.username = value;
            this.loginMessage = ''; // 清空提示信息
          })
      }

      // 密码输入
      Column({ space: 5 }) {
        Text('密码')
          .fontSize(16)
          .fontColor(Color.Gray)
          .align(Alignment.Start)
          .width('90%')

        TextInput({ text: this.password, placeholder: '请输入密码' })
          .type(InputType.Password)
          .width('90%')
          .height(50)
          .padding(10)
          .backgroundColor(Color.White)
          .borderRadius(8)
          .border({ width: 1, color: this.password ? Color.Blue : Color.Gray })
          .onChange((value: string) => {
            this.password = value;
            this.loginMessage = '';
          })
      }

      // 确认密码（仅注册时显示）
      if (this.isRegister) {
        Column({ space: 5 }) {
          Text('确认密码')
            .fontSize(16)
            .fontColor(Color.Gray)
            .align(Alignment.Start)
            .width('90%')

          TextInput({ text: this.confirmPassword, placeholder: '请再次输入密码' })
            .type(InputType.Password)
            .width('90%')
            .height(50)
            .padding(10)
            .backgroundColor(Color.White)
            .borderRadius(8)
            .border({ width: 1, color: this.confirmPassword ? Color.Blue : Color.Gray })
            .onChange((value: string) => {
              this.confirmPassword = value;
              this.loginMessage = '';
            })
        }
      }

      // 提示信息
      if (this.loginMessage) {
        Text(this.loginMessage)
          .fontSize(14)
          .fontColor(this.loginMessage.includes('成功') ? Color.Green : Color.Red)
          .margin({ top: 10 })
      }

      // 登录/注册按钮
      Button(this.isRegister ? '注册' : '登录')
        .width('90%')
        .height(50)
        .backgroundColor(Color.Blue)
        .fontColor(Color.White)
        .fontSize(18)
        .margin({ top: 20 })
        .onClick(() => {
          if (this.isRegister) {
            this.handleRegister();
          } else {
            this.handleLogin();
          }
        })

      // 切换登录/注册模式
      Row({ space: 10 }) {
        Text(this.isRegister ? '已有账户？' : '没有账户？')
          .fontSize(14)
          .fontColor(Color.Gray)

        Text(this.isRegister ? '去登录' : '去注册')
          .fontSize(14)
          .fontColor(Color.Blue)
          .decoration({ type: TextDecorationType.Underline })
          .onClick(() => {
            this.isRegister = !this.isRegister;
            this.clearInputs();
          })
      }
      .margin({ top: 20 })



    }
    .width('100%')
    .height('100%')
    .backgroundColor('#f5f5f5')
    .alignItems(HorizontalAlign.Center)
  }
}
