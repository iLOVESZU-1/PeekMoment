<template>
<view class="page">
  <pm-header title="好友"/>
  <view class="pad">
    <view v-if="directory">
      <view class="section-head">
        <text class="section-title">我的好友</text>
        <text class="muted">{{ directory.friends.length }} 位</text>
      </view>
      <button v-for="friend in directory.friends" :key="friend.id" class="friend-row"
        :aria-label="'与' + friend.displayName + '私信' + (friend.unread ? '，' + friend.unread + ' 条未读' : '')"
        @click="chat(friend.id)">
        <pm-avatar :user-id="friend.id" :name="friend.name"/>
        <view class="grow">
          <text class="author friend-summary">{{ friend.displayName }}</text>
          <text class="micro friend-summary">{{ friend.lastMessage?.text || '还没有私信' }}</text>
        </view>
        <text v-if="friend.spark" class="spark-badge">🔥 {{ friend.spark }} 天</text>
        <text v-if="friend.unread" class="unread-badge">{{ friend.unread > 99 ? '99+' : friend.unread }}</text>
        <text v-else class="muted" aria-hidden="true">›</text>
      </button>
      <view v-if="!directory.friends.length" class="empty">
        <text class="muted">还没有好友，可以从下方添加。</text>
      </view>
      <view v-if="directory.contacts.length">
        <view class="section-head"><text class="section-title">添加好友</text></view>
        <view v-for="contact in directory.contacts" :key="contact.id" class="friend-row">
          <pm-avatar :user-id="contact.id" :name="contact.name"/>
          <text class="author grow">{{ contact.name }}</text>
          <button class="secondary slim" :aria-label="'添加' + contact.name" @click="add(contact.id)">添加</button>
        </view>
      </view>
    </view>
    <view v-else-if="failed" class="empty">
      <text class="muted">好友列表暂时无法读取。</text>
      <button class="link" @click="refresh">重新加载</button>
    </view>
    <view v-else class="form-panel">
      <text class="body-small">登录后可以添加好友和发送私信。</text>
      <button class="primary wide" @click="signIn">登录演示账号</button>
    </view>
  </view>
</view>
</template>

<script>
import PmAvatar from '../../components/PmAvatar.vue'
import PmHeader from '../../components/PmHeader.vue'
import { addFriend, friendList } from '../../services/store.js'
import { open, problem } from '../../services/nav.js'

export default {
  components: { PmAvatar, PmHeader },
  data() { return { directory: null, failed: false } },
  onShow() { this.refresh() },
  methods: {
    refresh() {
      try {
        this.directory = friendList()
        this.failed = false
      } catch (error) {
        this.directory = null
        this.failed = true
        problem(error)
      }
    },
    add(id) {
      try {
        addFriend(id)
        this.refresh()
      } catch (error) { problem(error) }
    },
    chat(id) { open('chat', id) },
    signIn() { open('login') }
  }
}
</script>
