<template>
<view class="page chat-page">
  <view class="chat-header">
    <pm-header title="私信"/>
    <view v-if="thread" class="pad chat-contact">
      <pm-avatar :user-id="thread.friend.id" :name="thread.friend.name"/>
      <view class="grow">
        <text class="author friend-summary">{{ thread.friend.displayName }}</text>
        <text v-if="thread.friend.remark" class="micro">昵称 {{ thread.friend.name }}</text>
      </view>
      <button class="link" @click="editRemark">{{ thread.friend.remark ? '修改备注' : '设置备注' }}</button>
    </view>
    <view v-if="thread && editing" class="pad remark-form">
      <input v-model="remark" class="comment-input" maxlength="20" placeholder="留空可清除备注"
        aria-label="好友备注" @confirm="saveRemark"/>
      <button class="link dim" @click="editing = false">取消</button>
      <button class="primary slim" @click="saveRemark">保存</button>
    </view>
  </view>
  <template v-if="thread">
    <view class="pad chat-messages">
      <view class="spark-panel">
        <text v-if="thread.friend.spark" class="spark-badge">🔥 火花 {{ thread.friend.spark }} 天</text>
        <text v-else class="spark-title">火花未点亮</text>
        <text class="muted">双方同一天各发一条私信即可点亮，连续互动会增加天数。</text>
      </view>
      <view v-if="!thread.messages.length" class="empty">
        <text class="muted">还没有私信，发条消息打个招呼吧。</text>
      </view>
      <view v-for="(message, index) in thread.messages" :key="message.id">
        <text v-if="startsDay(index)" class="chat-date micro">{{ day(message.at) }}</text>
        <view class="chat-line" :class="{outgoing: message.senderId === thread.myId}">
          <view class="chat-bubble">
            <text class="chat-text">{{ message.text }}</text>
            <text class="micro chat-time">{{ time(message.at) }}</text>
          </view>
        </view>
      </view>
      <view id="chat-end"></view>
    </view>
    <view class="pad chat-composer">
      <input v-model="message" class="comment-input" maxlength="500" placeholder="写条私信…"
        aria-label="私信内容" confirm-type="send" @confirm="send"/>
      <button class="primary slim" :disabled="!message.trim()" @click="send">发送</button>
    </view>
  </template>
  <view v-else class="empty">
    <text class="muted">{{ unavailable }}</text>
    <button class="link" @click="friends">前往好友列表</button>
  </view>
</view>
</template>

<script>
import PmAvatar from '../../components/PmAvatar.vue'
import PmHeader from '../../components/PmHeader.vue'
import { clock, localDate, openConversation, sendMessage, setFriendRemark } from '../../services/store.js'
import { home, problem } from '../../services/nav.js'

export default {
  components: { PmAvatar, PmHeader },
  data() {
    return { id: '', thread: null, message: '', remark: '', editing: false, unavailable: '' }
  },
  onLoad(query) { this.id = query.id || '' },
  onShow() { this.refresh() },
  onReady() { this.scrollToLatest() },
  methods: {
    day: localDate,
    time: clock,
    startsDay(index) {
      const messages = this.thread.messages
      return index === 0 || localDate(messages[index].at) !== localDate(messages[index - 1].at)
    },
    refresh() {
      try {
        const thread = openConversation(this.id)
        if (this.thread && this.thread.myId !== thread.myId) {
          this.message = ''
          this.editing = false
        }
        this.thread = thread
      } catch (error) {
        this.thread = null
        this.message = ''
        this.editing = false
        this.unavailable = error?.message || '暂时无法打开该会话'
      }
    },
    send() {
      if (!this.message.trim()) return
      try {
        sendMessage(this.id, this.message)
        this.message = ''
        this.refresh()
        this.scrollToLatest()
      } catch (error) { problem(error) }
    },
    editRemark() {
      this.remark = this.thread.friend.remark
      this.editing = true
    },
    saveRemark() {
      try {
        setFriendRemark(this.id, this.remark)
        this.editing = false
        this.refresh()
      } catch (error) { problem(error) }
    },
    scrollToLatest() {
      if (!this.thread?.messages.length) return
      this.$nextTick(() => uni.pageScrollTo({ selector: '#chat-end', duration: 0 }))
    },
    friends() { home('friends') }
  }
}
</script>
