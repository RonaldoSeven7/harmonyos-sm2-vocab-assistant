import { ComponentContent, PersistenceV2 } from '@kit.ArkUI';
import { WeatherItem } from '../model/WeatherItem'
import { WeatherConstants } from '../WeatherConstants'
import { WeatherNetwork } from '../utils/WeatherNetwork'
import { City } from '../model/City';

@ObservedV2
class PersisData {
  @Trace num: number = 0;
}

@ObservedV2
class WeatherData {
  @Trace currentWeather: WeatherItem | null = null
  @Trace loading: boolean = false
  @Trace customLat: string = ''
  @Trace customLon: string = ''
  @Trace recentQueries: WeatherQuery[] = [] // 最近查询记录
}

class WeatherQuery {
  cityName: string
  latitude: number
  longitude: number
  timestamp: number

  constructor(cityName: string, latitude: number, longitude: number) {
    this.cityName = cityName
    this.latitude = latitude
    this.longitude = longitude
    this.timestamp = new Date().getTime()
  }
}

@Entry
@ComponentV2
struct NetPage {
  @Local prop: PersisData = PersistenceV2.connect(PersisData, () => new PersisData())!;
  @Local weatherData: WeatherData = new WeatherData()

  // 添加最近查询记录
  private addRecentQuery(cityName: string, latitude: number, longitude: number): void {
    const newQuery = new WeatherQuery(cityName, latitude, longitude)
    this.weatherData.recentQueries.unshift(newQuery)
    // 只保留最近5条记录
    if (this.weatherData.recentQueries.length > 5) {
      this.weatherData.recentQueries.pop()
    }
  }

  // 通过经纬度查询天气
  private queryByCoordinates(): void {
    const lat = parseFloat(this.weatherData.customLat)
    const lon = parseFloat(this.weatherData.customLon)

    if (isNaN(lat) || isNaN(lon)) {
      this.getUIContext().getPromptAction().showToast({
        message: '请输入有效的经纬度',
        duration: 2000,
        bottom: '50vp'
      })
      return
    }

    if (lat < -90 || lat > 90) {
      this.getUIContext().getPromptAction().showToast({
        message: '纬度范围应在-90到90之间',
        duration: 2000,
        bottom: '50vp'
      })
      return
    }

    if (lon < -180 || lon > 180) {
      this.getUIContext().getPromptAction().showToast({
        message: '经度范围应在-180到180之间',
        duration: 2000,
        bottom: '50vp'
      })
      return
    }

    const cityName = `位置 (${lat.toFixed(2)}, ${lon.toFixed(2)})`
    this.loadWeather(lat, lon, cityName)
    this.addRecentQuery(cityName, lat, lon)
    this.weatherData.customLat = ''
    this.weatherData.customLon = ''
  }

  async loadWeather(latitude: number, longitude: number, cityName: string) {
    this.weatherData.loading = true
    this.weatherData.currentWeather = null

    try {
      const weather = await WeatherNetwork.fetchWeather(latitude, longitude, cityName)
      if (weather) {
        this.weatherData.currentWeather = weather
        this.getUIContext().getPromptAction().showToast({
          message: '获取天气成功',
          duration: 1500,
          bottom: '50vp'
        })
      } else {
        this.weatherData.currentWeather = null
        this.getUIContext().getPromptAction().showToast({
          message: '获取天气失败',
          duration: 2000,
          bottom: '50vp'
        })
      }
    } catch (err) {
      this.weatherData.currentWeather = null
      this.getUIContext().getPromptAction().showToast({
        message: '网络错误，请重试',
        duration: 2000,
        bottom: '50vp'
      })

    } finally {
      this.weatherData.loading = false
    }
  }

  // 获取天气图标
  private getWeatherIcon(weatherCode: number): string {
    if (weatherCode === null || weatherCode === undefined) return '🌤️'

    // 根据天气代码返回对应图标
    if (weatherCode === 0) return '☀️' // 晴
    if (weatherCode <= 3) return '⛅' // 少云/多云
    if (weatherCode <= 48) return '🌫️' // 雾
    if (weatherCode <= 67 || weatherCode <= 99) return '🌧️' // 雨
    if (weatherCode <= 77) return '❄️' // 雪
    if (weatherCode <= 99) return '⛈️' // 雷暴
    return '🌤️'
  }

  // 根据温度获取背景颜色
  private getTemperatureColor(temp: number): ResourceColor {
    if (temp <= 0) return '#E3F2FD' // 冷色调
    if (temp <= 10) return '#E8F5E9' // 凉爽色调
    if (temp <= 20) return '#FFF3E0' // 温和色调
    if (temp <= 30) return '#FFEBEE' // 温暖色调
    return '#FCE4EC' // 炎热色调
  }

  build() {
    Navigation() {
      Scroll() {
        Column({ space: 24 }) {
          // 顶部标题区域
          Column({ space: 8 }) {
            Text("天气查询")
              .width("100%")
              .textAlign(TextAlign.Center)
              .fontSize(32)
              .fontWeight(FontWeight.Bold)
              .fontColor('#1A237E')

            Text("实时天气信息查询系统")
              .width("100%")
              .textAlign(TextAlign.Center)
              .fontSize(14)
              .fontColor('#5C6BC0')
          }
          .padding({ top: 20, bottom: 16 })
          .backgroundColor('#FFFFFF')
          .borderRadius(16)
          .shadow({ radius: 8, color: '#1A237E20', offsetX: 0, offsetY: 2 })
          .margin({ left: 16, right: 16 })

          // 城市快速选择区域
          Column({ space: 12 }) {
            Text("快速选择城市")
              .width("100%")
              .textAlign(TextAlign.Start)
              .fontSize(18)
              .fontWeight(FontWeight.Medium)
              .fontColor('#37474F')
              .padding({ left: 12 })

     List({space :8}){
       ForEach(WeatherConstants.CITIES, (city: City) => {
         ListItem(){
           Button(city.name) {
             Row({ space: 4 }) {
               Text(this.getWeatherIcon(Math.floor(Math.random() * 10))) // 模拟图标
                 .fontSize(16)
               Text(city.name)
                 .fontSize(14)
             }
           }
           .width(100)
           .height(48)
           .backgroundColor('#F5F5F5')
           .borderRadius(24)
           .border({ width: 2, color: '#E0E0E0' })
           .onClick(() => {
             this.loadWeather(city.latitude, city.longitude, city.name)
             this.addRecentQuery(city.name, city.latitude, city.longitude)
           })
         }
       })

     }.alignListItem(ListItemAlign.Center).listDirection(Axis.Horizontal)
.height(50)
            .width("92%")
          }
          .backgroundColor('#FFFFFF')
          .borderRadius(16)
          .padding({ top: 16, bottom: 16 })
          .shadow({ radius: 6, color: '#00000010', offsetX: 0, offsetY: 1 })
          .margin({ left: 16, right: 16 })

          // 经纬度查询区域
          Column({ space: 16 }) {
            Text("经纬度查询")
              .width("100%")
              .textAlign(TextAlign.Start)
              .fontSize(18)
              .fontWeight(FontWeight.Medium)
              .fontColor('#37474F')
              .padding({ left: 12 })

            // 纬度输入
            Row({ space: 8 }) {
              Text("纬度:")
                .fontSize(14)
                .fontColor('#546E7A')
                .width(60)

              TextInput({ placeholder: "例如: 39.9042", text: this.weatherData.customLat })
                .layoutWeight(1)
                .height(44)
                .padding(12)
                .backgroundColor('#FAFAFA')
                .borderRadius(8)
                .border({ width: 1, color: '#E0E0E0' })
                .onChange((value: string) => {
                  this.weatherData.customLat = value
                })
                .enterKeyType(EnterKeyType.Next)
            }
            .width('100%')
            .padding({ left: 12, right: 12 })

            // 经度输入
            Row({ space: 8 }) {
              Text("经度:")
                .fontSize(14)
                .fontColor('#546E7A')
                .width(60)

              TextInput({ placeholder: "例如: 116.4074", text: this.weatherData.customLon })
                .layoutWeight(1)
                .height(44)
                .padding(12)
                .backgroundColor('#FAFAFA')
                .borderRadius(8)
                .border({ width: 1, color: '#E0E0E0' })
                .onChange((value: string) => {
                  this.weatherData.customLon = value
                })
                .enterKeyType(EnterKeyType.Go)
                .onSubmit(() => {
                  this.queryByCoordinates()
                })
            }
            .width('100%')
            .padding({ left: 12, right: 12 })

            // 查询按钮
            Button("查询天气")
            .width('90%')
            .height(48)
            .backgroundColor('#1A73E8')
            .borderRadius(24)
            .margin({ top: 8 })
            .onClick(() => {
              this.queryByCoordinates()
            })
          }
          .backgroundColor('#FFFFFF')
          .borderRadius(16)
          .padding({ top: 20, bottom: 20 })
          .shadow({ radius: 6, color: '#00000010', offsetX: 0, offsetY: 1 })
          .margin({ left: 16, right: 16 })

          // 天气显示区域
          if (this.weatherData.loading) {
            Column({ space: 16 }) {
              LoadingProgress()
                .width(60)
                .height(60)
                .color('#1A73E8')

              Text('正在获取天气数据...')
                .fontSize(16)
                .fontColor('#5C6BC0')
            }
            .width('100%')
            .height(200)
            .justifyContent(FlexAlign.Center)
            .alignItems(HorizontalAlign.Center)
            .margin({ top: 20 })
          } else if (this.weatherData.currentWeather) {
            Column({ space: 20 }) {
              // 天气主信息卡片
              Column({ space: 12 }) {
                Row({ space: 8 }) {
                  Text(this.getWeatherIcon(this.weatherData.currentWeather.weathercode || 0))
                    .fontSize(48)

                  Column({ space: 4 }) {
                    Text(this.weatherData.currentWeather.cityName || '当前位置')
                      .fontSize(24)
                      .fontWeight(FontWeight.Bold)
                      .fontColor('#1A237E')

                    Text(new Date().toLocaleDateString() + ' ' +
                    new Date().toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' }))
                      .fontSize(14)
                      .fontColor('#5C6BC0')
                  }
                }

                Row({ space: 24 }) {
                  Column({ space: 4 }) {
                    Text(this.weatherData.currentWeather.temperature + '°C')
                      .fontSize(42)
                      .fontWeight(FontWeight.Bold)
                      .fontColor('#D32F2F')

                    Text('温度')
                      .fontSize(12)
                      .fontColor('#757575')
                  }

                  Column({ space: 4 }) {
                    Text(this.weatherData.currentWeather.getWeatherText())
                      .fontSize(18)
                      .fontWeight(FontWeight.Medium)
                      .fontColor('#1A237E')

                    Text('天气状况')
                      .fontSize(12)
                      .fontColor('#757575')
                  }
                }
                .justifyContent(FlexAlign.SpaceAround)
                .width('100%')
                .padding({ top: 8 })
              }
              .padding(20)
              .backgroundColor(this.getTemperatureColor(this.weatherData.currentWeather.temperature))
              .borderRadius(20)
              .shadow({ radius: 12, color: '#1A237E20', offsetX: 0, offsetY: 4 })

              // 详细天气信息网格
              Grid() {
                GridItem() {
                  Column({ space: 6 }) {
                    Text('🌬️')
                      .fontSize(20)
                    Text(this.weatherData.currentWeather.windspeed + ' km/h')
                      .fontSize(16)
                      .fontWeight(FontWeight.Medium)
                    Text('风速')
                      .fontSize(12)
                      .fontColor('#757575')
                  }
                  .justifyContent(FlexAlign.Center)
                  .alignItems(HorizontalAlign.Center)
                }

                GridItem() {
                  Column({ space: 6 }) {
                    Text('🧭')
                      .fontSize(20)
                    Text(this.weatherData.currentWeather.getWindDirection())
                      .fontSize(16)
                      .fontWeight(FontWeight.Medium)
                    Text('风向')
                      .fontSize(12)
                      .fontColor('#757575')
                  }
                  .justifyContent(FlexAlign.Center)
                  .alignItems(HorizontalAlign.Center)
                }

                GridItem() {
                  Column({ space: 6 }) {
                    Text('📏')
                      .fontSize(20)
                    Text(this.weatherData.currentWeather.elevation + ' 米')
                      .fontSize(16)
                      .fontWeight(FontWeight.Medium)
                    Text('海拔')
                      .fontSize(12)
                      .fontColor('#757575')
                  }
                  .justifyContent(FlexAlign.Center)
                  .alignItems(HorizontalAlign.Center)
                }

                GridItem() {
                  Column({ space: 6 }) {
                    Text('📍')
                      .fontSize(20)
                    Text(this.weatherData.currentWeather.winddirection + '°')
                      .fontSize(16)
                      .fontWeight(FontWeight.Medium)
                    Text('风向角度')
                      .fontSize(12)
                      .fontColor('#757575')
                  }
                  .justifyContent(FlexAlign.Center)
                  .alignItems(HorizontalAlign.Center)
                }
              }
              .columnsTemplate('1fr 1fr')
              .rowsTemplate('1fr 1fr')
              .columnsGap(12)
              .rowsGap(12)
              .width('100%')
              .height(160)
            }
            .width('90%')
            .padding(20)
            .backgroundColor('#FFFFFF')
            .borderRadius(24)
            .shadow({ radius: 12, color: '#00000015', offsetX: 0, offsetY: 4 })
            .margin({ left: 16, right: 16, top: 20 })
          }

          // 底部提示
          if (!this.weatherData.currentWeather && !this.weatherData.loading) {
            Column({ space: 12 }) {

              Text('请选择城市或输入经纬度查询天气')
                .fontSize(16)
                .fontColor('#9E9E9E')
                .textAlign(TextAlign.Center)

            }
            .width('100%')
            .padding(40)
            .justifyContent(FlexAlign.Center)
            .alignItems(HorizontalAlign.Center)
            .margin({ top: 40 })
          }


          // 最近查询记录
          if (this.weatherData.recentQueries.length > 0) {
            Column({ space: 12 }) {
              Text("最近查询")
                .width("100%")
                .textAlign(TextAlign.Start)
                .fontSize(18)
                .fontWeight(FontWeight.Medium)
                .fontColor('#37474F')
                .padding({ left: 12 })

              Column({ space: 8 }) {
                ForEach(this.weatherData.recentQueries, (query: WeatherQuery, index: number) => {
                  Button() {
                    Row({ space: 12 }) {
                      Column({ space: 4 }) {
                        Text(query.cityName)
                          .fontSize(15)
                          .fontWeight(FontWeight.Medium)
                          .fontColor('#1A237E')
                          .textAlign(TextAlign.Start)

                        Text(`经纬度: ${query.latitude.toFixed(2)}, ${query.longitude.toFixed(2)}`)
                          .fontSize(12)
                          .fontColor('#757575')
                          .textAlign(TextAlign.Start)
                      }
                      .layoutWeight(1)

                    }
                    .width('100%')
                  }
                  .width('100%')
                  .height(60)
                  .backgroundColor(index === 0 ? '#E8EAF6' : '#F5F5F5')
                  .borderRadius(12)
                  .border({ width: 1, color: index === 0 ? '#7986CB' : '#E0E0E0' })
                  .onClick(() => {
                    this.loadWeather(query.latitude, query.longitude, query.cityName)
                  })
                })
              }
              .width('100%')
              .padding({ left: 12, right: 12 })
            }
            .backgroundColor('#FFFFFF')
            .borderRadius(16)
            .padding({ top: 16, bottom: 20 })
            .shadow({ radius: 6, color: '#00000010', offsetX: 0, offsetY: 1 })
            .margin({ left: 16, right: 16 })
          }


          // 底部空间
          Blank()
            .height(40)
        }
        .width("100%")
        .backgroundColor('#F8F9FA')
      }
      .scrollBar(BarState.Off)
      .width('100%')
      .height('100%')
    }
    .title('天气查询')
    .titleMode(NavigationTitleMode.Mini)
    .hideToolBar(true)
    .height('100%')
    .width('100%')
  }
}
