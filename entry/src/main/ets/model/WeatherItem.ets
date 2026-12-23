export class WeatherItem {
  latitude: number = 0
  longitude: number = 0
  timezone: string = ''
  elevation: number = 0
  time: string = ''
  temperature: number = 0
  windspeed: number = 0
  winddirection: number = 0
  weathercode: number = 0
  is_day: number = 0
  cityName: string = ''

  constructor(data?: Record<string, Object>, cityName?: string) {
    if (data) {
      this.latitude = (data['latitude'] as number) || 0
      this.longitude = (data['longitude'] as number) || 0
      this.timezone = (data['timezone'] as string) || ''
      this.elevation = (data['elevation'] as number) || 0
      this.cityName = cityName || ''
      
      const currentWeather = data['current_weather'] as Record<string, Object>
      if (currentWeather) {
        this.time = (currentWeather['time'] as string) || ''
        this.temperature = (currentWeather['temperature'] as number) || 0
        this.windspeed = (currentWeather['windspeed'] as number) || 0
        this.winddirection = (currentWeather['winddirection'] as number) || 0
        this.weathercode = (currentWeather['weathercode'] as number) || 0
        this.is_day = (currentWeather['is_day'] as number) || 0
      }
    }
  }

  getWeatherText(): string {
    const weatherMap: Record<number, string> = {
      0: '晴天 ☀️',
      1: '基本晴天 🌤️',
      2: '部分多云 ⛅',
      3: '阴天 ☁️',
      45: '雾 🌫️',
      48: '雾凇',
      51: '小雨 🌦️',
      53: '中雨',
      55: '大雨',
      61: '阵雨',
      63: '中雨',
      65: '暴雨',
      71: '小雪',
      73: '中雪',
      75: '大雪',
      80: '雷阵雨',
      85: '雷暴',
      95: '雷暴',
      96: '雷暴伴冰雹',
      99: '强雷暴伴冰雹'
    }
    const text = weatherMap[this.weathercode]
    return text ? text : '未知'
  }

  getWindDirection(): string {
    const angle = this.winddirection
    if (angle >= 0 && angle < 22.5) return '北风'
    if (angle < 67.5) return '东北风'
    if (angle < 112.5) return '东风'
    if (angle < 157.5) return '东南风'
    if (angle < 202.5) return '南风'
    if (angle < 247.5) return '西南风'
    if (angle < 292.5) return '西风'
    if (angle < 337.5) return '西北风'
    return '北风'
  }
}
