import { City } from './model/City'

export class WeatherConstants {
  static readonly CITIES: City[] = [
    new City('北京', 39.9042, 116.4074),
    new City('上海', 31.2304, 121.4737),
    new City('广州', 23.1291, 113.2644),
    new City('深圳', 22.5431, 114.0579),
    new City('成都', 30.5728, 104.0668),
    new City('武汉', 30.5928, 114.3055)
  ]

  static getWeatherUrl(latitude: number, longitude: number): string {
    return `https://api.open-meteo.com/v1/forecast?latitude=${latitude}&longitude=${longitude}&current_weather=true&timezone=Asia/Shanghai`
  }
}
