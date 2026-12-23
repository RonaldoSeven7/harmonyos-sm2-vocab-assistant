import http from '@ohos.net.http'
import { WeatherItem } from '../model/WeatherItem'

export class WeatherNetwork {
  static async fetchWeather(latitude: number, longitude: number, cityName: string): Promise<WeatherItem | null> {
    const url = `https://api.open-meteo.com/v1/forecast?latitude=${latitude}&longitude=${longitude}&current_weather=true&timezone=Asia/Shanghai`
    const httpRequest = http.createHttp()

    try {
      const response = await httpRequest.request(url, {
        method: http.RequestMethod.GET,
        header: {
          'Content-Type': 'application/json'
        },
        connectTimeout: 10000,
        readTimeout: 10000
      })

      if (response.responseCode === 200) {
        const resultStr = response.result.toString()
        const data = JSON.parse(resultStr) as Record<string, Object>
        const weatherItem = new WeatherItem(data, cityName)
        return weatherItem
      } else {
        return null
      }
    } catch (err) {
      return null
    } finally {
      httpRequest.destroy()
    }
  }
}
