import { ProxyAgent, setGlobalDispatcher } from 'undici'

const proxy =
  process.env.GLADOS_PROXY ||
  process.env.HTTPS_PROXY ||
  process.env.https_proxy ||
  ''

if (proxy) {
  setGlobalDispatcher(new ProxyAgent(proxy))
  console.log(`[网络] Node 请求走代理: ${proxy}`)
} else {
  console.log('[网络] 未配置代理，Node 请求直连')
}
