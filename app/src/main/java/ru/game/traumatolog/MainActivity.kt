package ru.game.traumatolog

import android.app.Activity
import android.os.Bundle
import android.opengl.GLES20
import android.opengl.GLSurfaceView
import android.opengl.Matrix
import android.view.Gravity
import android.view.MotionEvent
import android.widget.Button
import android.widget.FrameLayout
import android.widget.LinearLayout
import android.widget.TextView
import android.graphics.Color
import android.view.View
import android.view.ViewGroup
import kotlin.math.cos
import kotlin.math.sin

class MainActivity : Activity() {
    private lateinit var scene: TrainingView
    private lateinit var status: TextView
    private var step = 0

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        window.statusBarColor = Color.rgb(8, 15, 27)
        window.navigationBarColor = Color.rgb(8, 15, 27)
        scene = TrainingView(this)
        val root = FrameLayout(this)
        root.addView(scene, FrameLayout.LayoutParams(-1, -1))
        val hud = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(24, 22, 24, 20)
        }
        status = TextView(this).apply {
            text = "ОБУЧЕНИЕ • СЦЕНАРИЙ 1/3\nОсмотр учебного кабинета"
            setTextColor(Color.WHITE); textSize = 17f
            setBackgroundColor(0xAA0B1524.toInt()); setPadding(18, 14, 18, 14)
        }
        hud.addView(status)
        val spacer = View(this)
        hud.addView(spacer, LinearLayout.LayoutParams(1, 0, 1f))
        val controls = LinearLayout(this).apply { orientation = LinearLayout.HORIZONTAL; gravity = Gravity.CENTER }
        fun control(label: String, action: () -> Unit) {
            val b = Button(this).apply { text = label; textSize = 12f; setOnClickListener { action() } }
            controls.addView(b, LinearLayout.LayoutParams(0, 58, 1f).apply { setMargins(3, 0, 3, 0) })
        }
        control("◀") { scene.move(-0.45f, 0f) }
        control("▲") { scene.move(0f, 0.65f) }
        control("▼") { scene.move(0f, -0.45f) }
        control("▶") { scene.move(0.45f, 0f) }
        hud.addView(controls)
        val action = Button(this).apply {
            text = "ОСМОТРЕТЬ ОБЪЕКТ"
            setOnClickListener {
                step = (step + 1).coerceAtMost(3)
                status.text = when (step) {
                    1 -> "ЭТАП 1/3 • ОСМОТР\nИзучен учебный манекен. Найди диагностический планшет."
                    2 -> "ЭТАП 2/3 • АНАЛИЗ\nУчебные данные просмотрены. Подойди к рентген-панели."
                    else -> "СЦЕНАРИЙ ЗАВЕРШЁН\nВсе игровые точки осмотрены. Нажми ещё раз для повторного прохождения."
                }
                if (step == 3) { step = 0 }
            }
        }
        hud.addView(action, LinearLayout.LayoutParams(-1, 56).apply { topMargin = 6 })
        val params = FrameLayout.LayoutParams(-1, -1, Gravity.BOTTOM)
        params.height = ViewGroup.LayoutParams.MATCH_PARENT
        root.addView(hud, params)
        setContentView(root)
    }

    override fun onResume() { super.onResume(); scene.onResume() }
    override fun onPause() { scene.onPause(); super.onPause() }
}

private class TrainingView(activity: Activity) : GLSurfaceView(activity) {
    private val gameRenderer = RoomRenderer()
    private var lastX = 0f
    private var lastY = 0f
    init {
        setEGLContextClientVersion(2)
        setRenderer(gameRenderer)
        renderMode = RENDERMODE_CONTINUOUSLY
        setOnTouchListener { _, e ->
            if (e.action == MotionEvent.ACTION_DOWN) { lastX = e.x; lastY = e.y }
            if (e.action == MotionEvent.ACTION_MOVE) {
                val dx = e.x - lastX; val dy = e.y - lastY
                gameRenderer.turn(dx * 0.25f, dy * 0.2f)
                lastX = e.x; lastY = e.y
            }
            true
        }
    }
    fun move(side: Float, forward: Float) = gameRenderer.move(side, forward)
}

private class RoomRenderer : GLSurfaceView.Renderer {
    private val projection = FloatArray(16)
    private val view = FloatArray(16)
    private val vp = FloatArray(16)
    private val model = FloatArray(16)
    private val mvp = FloatArray(16)
    private lateinit var program: Shader
    @Volatile private var px = 0f
    @Volatile private var pz = 3.6f
    @Volatile private var yaw = 0f
    @Volatile private var pitch = 0f

    override fun onSurfaceCreated(gl: javax.microedition.khronos.opengles.GL10?, config: javax.microedition.khronos.egl.EGLConfig?) {
        GLES20.glClearColor(0.035f, 0.055f, 0.085f, 1f)
        GLES20.glEnable(GLES20.GL_DEPTH_TEST)
        program = Shader()
    }
    override fun onSurfaceChanged(gl: javax.microedition.khronos.opengles.GL10?, width: Int, height: Int) {
        GLES20.glViewport(0, 0, width, height)
        Matrix.perspectiveM(projection, 0, 68f, width.toFloat() / height.coerceAtLeast(1), 0.1f, 80f)
    }
    override fun onDrawFrame(gl: javax.microedition.khronos.opengles.GL10?) {
        GLES20.glClear(GLES20.GL_COLOR_BUFFER_BIT or GLES20.GL_DEPTH_BUFFER_BIT)
        val lookX = px + sin(Math.toRadians(yaw.toDouble())).toFloat()
        val lookZ = pz - cos(Math.toRadians(yaw.toDouble())).toFloat()
        Matrix.setLookAtM(view, 0, px, 1.65f, pz, lookX, 1.65f + pitch * 0.008f, lookZ, 0f, 1f, 0f)
        Matrix.multiplyMM(vp, 0, projection, 0, view, 0)
        // Floor, ceiling and walls
        cube(0f, -0.12f, 0f, 8f, 0.2f, 10f, 0.17f, 0.23f, 0.31f)
        cube(0f, 3.2f, 0f, 8f, 0.15f, 10f, 0.11f, 0.17f, 0.23f)
        cube(-4f, 1.5f, 0f, 0.15f, 3.2f, 10f, 0.20f, 0.29f, 0.38f)
        cube(4f, 1.5f, 0f, 0.15f, 3.2f, 10f, 0.20f, 0.29f, 0.38f)
        cube(0f, 1.5f, -5f, 8f, 3.2f, 0.15f, 0.16f, 0.25f, 0.34f)
        // Training room furniture and three interactable stations
        cube(-1.8f, 0.55f, -1.3f, 1.35f, 0.12f, 0.8f, 0.42f, 0.49f, 0.57f)
        cube(-1.8f, 1.05f, -1.3f, 0.42f, 0.82f, 0.25f, 0.72f, 0.82f, 0.88f)
        cube(1.7f, 0.9f, -2.0f, 1.0f, 0.12f, 0.7f, 0.12f, 0.58f, 0.67f)
        cube(1.7f, 1.45f, -2.0f, 0.8f, 0.52f, 0.08f, 0.1f, 0.72f, 0.86f)
        cube(0f, 1.25f, -4.7f, 1.5f, 1.0f, 0.08f, 0.07f, 0.55f, 0.68f)
        cube(0f, 1.25f, -4.55f, 0.8f, 0.58f, 0.04f, 0.24f, 0.84f, 0.94f)
        // Ceiling light panels
        cube(-1.7f, 3.08f, -1.8f, 1.1f, 0.025f, 0.65f, 0.7f, 0.9f, 0.98f)
        cube(1.7f, 3.08f, -3.8f, 1.1f, 0.025f, 0.65f, 0.7f, 0.9f, 0.98f)
    }
    fun turn(dx: Float, dy: Float) { yaw = (yaw + dx) % 360f; pitch = (pitch + dy).coerceIn(-50f, 50f) }
    fun move(side: Float, forward: Float) {
        val a = Math.toRadians(yaw.toDouble())
        px = (px + (cos(a).toFloat() * side + sin(a).toFloat() * forward)).coerceIn(-3.3f, 3.3f)
        pz = (pz + (sin(a).toFloat() * side - cos(a).toFloat() * forward)).coerceIn(-4.3f, 4.2f)
    }
    private fun cube(x: Float, y: Float, z: Float, sx: Float, sy: Float, sz: Float, r: Float, g: Float, b: Float) {
        Matrix.setIdentityM(model, 0)
        Matrix.translateM(model, 0, x, y, z)
        Matrix.scaleM(model, 0, sx, sy, sz)
        Matrix.multiplyMM(mvp, 0, vp, 0, model, 0)
        program.draw(mvp, r, g, b)
    }
}

private class Shader {
    private val program: Int
    private val pos: Int
    private val color: Int
    private val matrix: Int
    private val vertices = java.nio.ByteBuffer.allocateDirect(108 * 4).order(java.nio.ByteOrder.nativeOrder()).asFloatBuffer().apply {
        put(floatArrayOf(
            -0.5f,-0.5f,0.5f, 0.5f,-0.5f,0.5f, 0.5f,0.5f,0.5f, -0.5f,-0.5f,0.5f, 0.5f,0.5f,0.5f, -0.5f,0.5f,0.5f,
            0.5f,-0.5f,-0.5f, -0.5f,-0.5f,-0.5f, -0.5f,0.5f,-0.5f, 0.5f,-0.5f,-0.5f, -0.5f,0.5f,-0.5f, 0.5f,0.5f,-0.5f,
            -0.5f,-0.5f,-0.5f, -0.5f,-0.5f,0.5f, -0.5f,0.5f,0.5f, -0.5f,-0.5f,-0.5f, -0.5f,0.5f,0.5f, -0.5f,0.5f,-0.5f,
            0.5f,-0.5f,0.5f, 0.5f,-0.5f,-0.5f, 0.5f,0.5f,-0.5f, 0.5f,-0.5f,0.5f, 0.5f,0.5f,-0.5f, 0.5f,0.5f,0.5f,
            -0.5f,0.5f,0.5f, 0.5f,0.5f,0.5f, 0.5f,0.5f,-0.5f, -0.5f,0.5f,0.5f, 0.5f,0.5f,-0.5f, -0.5f,0.5f,-0.5f,
            -0.5f,-0.5f,-0.5f, 0.5f,-0.5f,-0.5f, 0.5f,-0.5f,0.5f, -0.5f,-0.5f,-0.5f, 0.5f,-0.5f,0.5f, -0.5f,-0.5f,0.5f
        ))
        position(0)
    }
    init {
        val vs = compile(GLES20.GL_VERTEX_SHADER, "attribute vec4 aPosition; uniform mat4 uMVP; void main(){ gl_Position=uMVP*aPosition; }")
        val fs = compile(GLES20.GL_FRAGMENT_SHADER, "precision mediump float; uniform vec4 uColor; void main(){ gl_FragColor=uColor; }")
        program = GLES20.glCreateProgram().also { GLES20.glAttachShader(it, vs); GLES20.glAttachShader(it, fs); GLES20.glLinkProgram(it) }
        pos = GLES20.glGetAttribLocation(program, "aPosition")
        color = GLES20.glGetUniformLocation(program, "uColor")
        matrix = GLES20.glGetUniformLocation(program, "uMVP")
    }
    private fun compile(type: Int, source: String): Int = GLES20.glCreateShader(type).also {
        GLES20.glShaderSource(it, source); GLES20.glCompileShader(it)
    }
    fun draw(mvp: FloatArray, r: Float, g: Float, b: Float) {
        GLES20.glUseProgram(program)
        vertices.position(0)
        GLES20.glEnableVertexAttribArray(pos)
        GLES20.glVertexAttribPointer(pos, 3, GLES20.GL_FLOAT, false, 12, vertices)
        GLES20.glUniformMatrix4fv(matrix, 1, false, mvp, 0)
        GLES20.glUniform4f(color, r, g, b, 1f)
        GLES20.glDrawArrays(GLES20.GL_TRIANGLES, 0, 36)
    }
}
