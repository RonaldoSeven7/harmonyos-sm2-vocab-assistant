import { ReadStateCode, TextReader } from "@kit.SpeechKit";
import common from '@ohos.app.ability.common';

@ObservedV2
export class TextReaderUtil {
  private static instance: TextReaderUtil | null = null
  private isInit: boolean = false
  private readInfoList: TextReader.ReadInfo[] = []
  private selectedReadInfo: TextReader.ReadInfo | null = null
  @Trace isPaused: boolean = true
  @Trace playState: ReadStateCode = ReadStateCode.WAITING
  @Trace isLoop: boolean = false
  @Trace queueIndex: number = 0
  @Trace isRecy: boolean = false
  private hasListener: boolean = false
  private context: common.Context | null = null

  private constructor() {
    this.reset()
  }

  static getInstance(): TextReaderUtil {
    if (!TextReaderUtil.instance) {
      TextReaderUtil.instance = new TextReaderUtil()
    }
    return TextReaderUtil.instance
  }

  async init(context?: common.Context): Promise<boolean> {
    if (this.isInit) {
      return true
    }

    if (context) {
      this.context = context
    } else {
      try {
        this.context = getContext(this) as common.Context
      } catch (e) {
        return false
      }
    }

    const readerParam: TextReader.ReaderParam = {
      isVoiceBrandVisible: false,
      businessBrandInfo: {
        panelName: '单词朗读',
      }
    }

    try {
      await TextReader.init(this.context, readerParam)
      this.isInit = true
      this.setActionListener()
      return true
    } catch (err) {
      this.isInit = false
      return false
    }
  }

  private setActionListener() {
    if (this.hasListener) {
      return
    }
    this.hasListener = true

    TextReader.on('stateChange', async (state: TextReader.ReadState) => {
      await this.onStateChanged(state)
    })

    TextReader.on('requestMore', async () => {
    })
  }

  private async onStateChanged(state: TextReader.ReadState) {
    if (!this.selectedReadInfo || this.selectedReadInfo.id !== state.id) {
      return
    }

    switch (state.state) {
      case ReadStateCode.COMPLETED:
        this.isPaused = false
        this.playState = ReadStateCode.COMPLETED
        await this.playNextInQueue()
        break
      case ReadStateCode.PLAYING:
        this.isPaused = false
        this.playState = ReadStateCode.PLAYING
        break
      case ReadStateCode.PAUSED:
        this.isPaused = true
        this.playState = ReadStateCode.PAUSED
        break
      default:
        this.isPaused = false
        this.playState = ReadStateCode.WAITING
        break
    }
  }

  private async playNextInQueue() {
    if (!this.isRecy) {
      this.queueIndex++
    }
    if (this.queueIndex >= this.readInfoList.length) {
      if (this.isLoop) {
        this.queueIndex = 0
      } else {
        await this.stopAndReset()
        return
      }
    }
    const next = this.readInfoList[this.queueIndex]
    if (next) {
      await this.startRead(next, false)
    }
  }

  async startRead(readInfo: TextReader.ReadInfo, resetQueue: boolean = true, context?: common.Context) {
    if (!this.isInit) {
      const ok = await this.init(context)
      if (!ok) {
        return
      }
    }

    if (resetQueue) {
      await this.stopAndReset()
      this.readInfoList = [readInfo]
      this.queueIndex = 0
    }

    this.selectedReadInfo = readInfo
    this.isPaused = false
    this.playState = ReadStateCode.PLAYING

    try {
      await TextReader.start(this.readInfoList, readInfo.id)
    } catch (err) {
      this.reset()
    }
  }

  async startReadList(list: TextReader.ReadInfo[], startIndex: number = 0, context?: common.Context) {
    if (!list || list.length === 0) {
      return
    }
    await this.stopAndReset()
    this.readInfoList = list
    this.queueIndex = startIndex
    await this.startRead(this.readInfoList[this.queueIndex], false, context)
  }

  async pause() {
    try {
      await TextReader.pause()
      this.isPaused = true
      this.playState = ReadStateCode.PAUSED
    } catch (err) {
    }
  }

  async resume() {
    try {
      await TextReader.resume()
      this.isPaused = false
      this.playState = ReadStateCode.PLAYING
    } catch (err) {
    }
  }

  async stopAndReset() {
    try {
      await TextReader.stop()
      TextReader.hideMinibar()
      TextReader.hidePanel()
      this.isLoop = false
    } catch (err) {
    } finally {
      this.reset()
    }
  }

  async release() {
    try {
      await TextReader.release()
      this.isInit = false
      TextReader.hidePanel()
      this.reset()
    } catch (err) {
    }
  }

  queryState(): ReadStateCode {
    return this.playState
  }

  private reset() {
    this.readInfoList = []
    this.selectedReadInfo = null
    this.queueIndex = 0
    this.isPaused = false
    this.playState = ReadStateCode.WAITING
    this.isLoop = false
  }
}
