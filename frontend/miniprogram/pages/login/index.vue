<template>
<view class="page">
  <pm-header title="登录"/>
  <view class="pad">
    <view class="form-panel">
      <text class="section-title">选择账号</text>
      <text class="body-small">切换演示账号可体验私信收发，记录保存在本机。</text>
      <button v-for="account in accounts" :key="account.id" class="account-option"
        :aria-label="'以' + account.name + '登录'" @click="enter(account.id)">
        <pm-avatar :user-id="account.id" :name="account.name" />
        <text class="author grow">{{ account.name }}</text>
        <text class="link">{{ account.id === currentId ? '当前账号' : '登录' }}</text>
      </button>
    </view>
  </view>
</view>
</template>
<script>
import PmAvatar from '../../components/PmAvatar.vue'
import PmHeader from '../../components/PmHeader.vue'
import {login, user} from '../../services/store.js'
import {demoAccounts} from '../../services/seed.js'
import {back,problem} from '../../services/nav.js'
export default {
  components: { PmHeader, PmAvatar },
  data() { return { next: '', accounts: demoAccounts, currentId: '' } },
  onLoad(query) {
    this.next = query.next || ''
    this.currentId = user()?.id || ''
  },
  methods: {
    enter(id) {
      try {
        login(id)
        if (this.next === 'compose') uni.redirectTo({ url: '/pages/compose/index' })
        else back()
      } catch (error) { problem(error) }
    }
  }
}
</script>
