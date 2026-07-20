import { defineConfig } from 'vite'
import vue from '@vitejs/plugin-vue'
import tailwindcss from '@tailwindcss/vite'

const LAMBDA_TARGETS: Record<string, string> = {
  '/api/top-goleadores':
    'http://cfzm88nm1w6p0z37bz5el3j3d1vxf82p.lambda-url.us-east-1.localhost.localstack.cloud:4566',
  '/api/goles-por-seleccion':
    'http://tlqpbz7idxjxt8noq35y4frzqz3jveln.lambda-url.us-east-1.localhost.localstack.cloud:4566',
  '/api/dist-posiciones':
    'http://vnl5ud7ikk2ukc84vytqhz5qkh35g3cs.lambda-url.us-east-1.localhost.localstack.cloud:4566',
  '/api/xg-goals':
    'http://4dnyvk9pr4pgdh55i5xr60mad4mh0y07.lambda-url.us-east-1.localhost.localstack.cloud:4566',
  '/api/dist-edad':
    'http://b9q6b9rpc3wx95rwai1nw4f4247oqe96.lambda-url.us-east-1.localhost.localstack.cloud:4566',
  '/api/tarjetas-equipo':
    'http://xs59b6ha29r9ymw8gc95pnucz68uom35.lambda-url.us-east-1.localhost.localstack.cloud:4566',
  '/api/jugadores-jovenes':
    'http://owuy8a1esprk4cx3ysl9x8oq11114tyy.lambda-url.us-east-1.localhost.localstack.cloud:4566',
  '/api/peliculas-por-decada':
    'http://jg0vxyqpb4vykdbi2l0grcyf3z3au6pk.lambda-url.us-east-1.localhost.localstack.cloud:4566',
  '/api/top-directores':
    'http://tvv5d8ozyct9bbx3j1b0fy3sqoz13wdx.lambda-url.us-east-1.localhost.localstack.cloud:4566',
  '/api/peliculas-por-genero':
    'http://8ljsmntd0gx5a9z5t989t2qfa3h01tx9.lambda-url.us-east-1.localhost.localstack.cloud:4566',
  '/api/peliculas-por-pais':
    'http://wbdsi22q4chgfnd9eis8xh07y1ysnnek.lambda-url.us-east-1.localhost.localstack.cloud:4566',
  '/api/top-peliculas-rating':
    'http://u2hr98nmsqefqxky56yttskbw98qp4qf.lambda-url.us-east-1.localhost.localstack.cloud:4566',
  '/api/top-peliculas-recaudacion':
    'http://x4thhmq9cbv09lnc2e4w65kf3wurj1qr.lambda-url.us-east-1.localhost.localstack.cloud:4566',
  '/api/budget-vs-revenue':
    'http://po62usvgnk1h8gdmrtabvtyrtwl8uqwz.lambda-url.us-east-1.localhost.localstack.cloud:4566',
  '/api/peliculas-por-clasificacion':
    'http://jwv80ylmh2neot7rmnehzixkxirluhy0.lambda-url.us-east-1.localhost.localstack.cloud:4566',
}

function buildProxy() {
  const proxy: Record<string, object> = {}
  for (const [path, target] of Object.entries(LAMBDA_TARGETS)) {
    proxy[path] = {
      target,
      changeOrigin: true,
      configure: (proxyInstance: any) => {
        proxyInstance.on('proxyReq', (proxyReq: any) => {
          proxyReq.removeHeader('origin')
          proxyReq.removeHeader('referer')
        })
      },
    }
  }
  return proxy
}

export default defineConfig({
  plugins: [tailwindcss(), vue()],
  server: { proxy: buildProxy() },
})
