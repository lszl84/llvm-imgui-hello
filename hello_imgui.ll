; Pure LLVM IR + cimgui + GLFW - 1024x768 window

target triple = "x86_64-unknown-linux-gnu"

; GLFW
declare i32 @glfwInit()
declare void @glfwTerminate()
declare i8* @glfwCreateWindow(i32, i32, i8*, i8*, i8*)
declare void @glfwDestroyWindow(i8*)
declare void @glfwMakeContextCurrent(i8*)
declare i32 @glfwWindowShouldClose(i8*)
declare void @glfwPollEvents()
declare void @glfwSwapBuffers(i8*)
declare void @glfwSwapInterval(i32)
declare void @glfwGetWindowSize(i8*, i32*, i32*)
declare void @glfwGetFramebufferSize(i8*, i32*, i32*)
declare void @glfwGetMonitorContentScale(i8*, float*, float*)
declare i8* @glfwGetPrimaryMonitor()
declare void @glfwWindowHint(i32, i32)

; OpenGL
declare void @glClearColor(float, float, float, float)
declare void @glClear(i32)
declare void @glViewport(i32, i32, i32, i32)

; cimgui
declare i8* @igCreateContext(i8*)
declare void @igDestroyContext(i8*)
declare i8* @igGetIO()
declare i8* @igGetStyle()
declare void @igNewFrame()
declare void @igRender()
declare i8* @igGetDrawData()
declare i32 @igBegin(i8*, i8*, i32)
declare void @igEnd()
declare void @igSetNextWindowPos(<2 x float>, i32)
declare void @igSetNextWindowSize(<2 x float>, i32)
declare i32 @igButtonEx(i8*, <2 x float>)
declare void @igText(i8*, ...)
declare void @igSpacing()
declare void @igSetCursorPosX(float)
declare float @igGetWindowWidth()
declare <2 x float> @igCalcTextSize(i8*)
declare void @ImGuiStyle_ScaleAllSizes(i8*, float)

; Backends (OpenGL2)
declare i32 @_Z28ImGui_ImplGlfw_InitForOpenGLP10GLFWwindowb(i8*, i32)
declare void @_Z23ImGui_ImplGlfw_Shutdownv()
declare void @_Z23ImGui_ImplGlfw_NewFramev()
declare void @_Z22ImGui_ImplOpenGL2_Initv()
declare void @_Z26ImGui_ImplOpenGL2_Shutdownv()
declare void @_Z26ImGui_ImplOpenGL2_NewFramev()
declare void @_Z32ImGui_ImplOpenGL2_RenderDrawDataP10ImDrawData(i8*)

; Strings
@title = private constant [16 x i8] c"LLVM IR + ImGui\00"
@btn_show = private constant [11 x i8] c"Show Hello\00"
@btn_hide = private constant [11 x i8] c"Hide Hello\00"
@hello_msg = private constant [7 x i8] c"Hello!\00"
@win_name = private constant [11 x i8] c"##controls\00"

; Floats - 1024x768 base size
@f_1024 = private constant i32 1149173760  ; 1024.0
@f_768 = private constant i32 1140981760   ; 768.0
@f_80 = private constant i32 1117782016    ; 80.0
@f_0_2 = private constant i32 1045220557  ; 0.2
@f_0_3 = private constant i32 1050253722  ; 0.3
@f_0_5 = private constant i32 1056964608  ; 0.5
@f_1 = private constant i32 1065353216    ; 1.0

; State
@show_hello = private global i32 1
@scale = private global float 1.0

define float @load_f(i32* %p) {
  %f = bitcast i32* %p to float*
  %v = load float, float* %f
  ret float %v
}

define void @set_vec2(i8* %p, float %x, float %y) {
  %f = bitcast i8* %p to float*
  store float %x, float* %f
  %f2 = getelementptr float, float* %f, i64 1
  store float %y, float* %f2
  ret void
}

define <2 x float> @mk_vec2(float %x, float %y) {
  %v0 = insertelement <2 x float> undef, float %x, i32 0
  %v1 = insertelement <2 x float> %v0, float %y, i32 1
  ret <2 x float> %v1
}

define i32 @main() {
entry:
  %init = call i32 @glfwInit()
  %ok = icmp ne i32 %init, 0
  br i1 %ok, label %setup, label %cleanup

setup:
  call void @glfwWindowHint(i32 131073, i32 3)
  call void @glfwWindowHint(i32 131074, i32 3)
  call void @glfwWindowHint(i32 131077, i32 1)
  
  ; Get DPI scale
  %mon = call i8* @glfwGetPrimaryMonitor()
  %sx = alloca float
  %sy = alloca float
  call void @glfwGetMonitorContentScale(i8* %mon, float* %sx, float* %sy)
  %s = load float, float* %sx
  store float %s, float* @scale
  
  ; Create scaled window (1024x768 * scale)
  %f_w = call float @load_f(i32* @f_1024)
  %f_h = call float @load_f(i32* @f_768)
  %sw = fmul float %f_w, %s
  %sh = fmul float %f_h, %s
  %wi = fptoui float %sw to i32
  %hi = fptoui float %sh to i32
  %tit = getelementptr [16 x i8], [16 x i8]* @title, i64 0, i64 0
  %win = call i8* @glfwCreateWindow(i32 %wi, i32 %hi, i8* %tit, i8* null, i8* null)
  %bad = icmp eq i8* %win, null
  br i1 %bad, label %cleanup, label %init2

init2:
  call void @glfwMakeContextCurrent(i8* %win)
  call void @glfwSwapInterval(i32 1)
  
  %ctx = call i8* @igCreateContext(i8* null)
  call i32 @_Z28ImGui_ImplGlfw_InitForOpenGLP10GLFWwindowb(i8* %win, i32 1)
  call void @_Z22ImGui_ImplOpenGL2_Initv()
  
  ; Apply scaling
  %sc = load float, float* @scale
  %sty = call i8* @igGetStyle()
  call void @ImGuiStyle_ScaleAllSizes(i8* %sty, float %sc)
  %io = call i8* @igGetIO()
  %fsp = getelementptr i8, i8* %io, i64 56
  %fsf = bitcast i8* %fsp to float*
  store float %sc, float* %fsf
  
  br label %loop

loop:
  %cls = call i32 @glfwWindowShouldClose(i8* %win)
  %ex = icmp ne i32 %cls, 0
  br i1 %ex, label %end, label %frame

frame:
  call void @glfwPollEvents()
  
  ; Window size for ImGui (logical coordinates)
  %ww = alloca i32
  %wh = alloca i32
  call void @glfwGetWindowSize(i8* %win, i32* %ww, i32* %wh)
  %winW = load i32, i32* %ww
  %winH = load i32, i32* %wh
  
  ; Framebuffer size for glViewport
  %fbw = alloca i32
  %fbh = alloca i32
  call void @glfwGetFramebufferSize(i8* %win, i32* %fbw, i32* %fbh)
  %fbW = load i32, i32* %fbw
  %fbH = load i32, i32* %fbh
  
  call void @_Z26ImGui_ImplOpenGL2_NewFramev()
  call void @_Z23ImGui_ImplGlfw_NewFramev()
  call void @igNewFrame()
  
  ; Fullscreen ImGui window (use WINDOW size, not framebuffer)
  %wf = sitofp i32 %winW to float
  %hf = sitofp i32 %winH to float
  
  %pos = call <2 x float> @mk_vec2(float 0.0, float 0.0)
  %siz = call <2 x float> @mk_vec2(float %wf, float %hf)
  call void @igSetNextWindowPos(<2 x float> %pos, i32 0)
  call void @igSetNextWindowSize(<2 x float> %siz, i32 0)
  
  %wn = getelementptr [11 x i8], [11 x i8]* @win_name, i64 0, i64 0
  %flg = or i32 1, 2
  %flg2 = or i32 %flg, 4
  %flg3 = or i32 %flg2, 32
  %op = alloca i8
  call i32 @igBegin(i8* %wn, i8* %op, i32 %flg3)
  
  %wwf = call float @igGetWindowWidth()
  call void @igSpacing()
  
  ; Button with scaling
  %sc2 = load float, float* @scale
  %f8 = call float @load_f(i32* @f_80)
  %bw = fmul float %f8, %sc2
  %wwh = fdiv float %wwf, 2.0
  %bwh = fdiv float %bw, 2.0
  %bx = fsub float %wwh, %bwh
  call void @igSetCursorPosX(float %bx)
  
  %st = load i32, i32* @show_hello
  %vis = icmp ne i32 %st, 0
  br i1 %vis, label %hide, label %show

hide:
  %bhide = getelementptr [11 x i8], [11 x i8]* @btn_hide, i64 0, i64 0
  %sz1 = call <2 x float> @mk_vec2(float %bw, float 0.0)
  %c1 = call i32 @igButtonEx(i8* %bhide, <2 x float> %sz1)
  br label %click

show:
  %bshow = getelementptr [11 x i8], [11 x i8]* @btn_show, i64 0, i64 0
  %sz2 = call <2 x float> @mk_vec2(float %bw, float 0.0)
  %c2 = call i32 @igButtonEx(i8* %bshow, <2 x float> %sz2)
  br label %click

click:
  %cl = phi i32 [%c1, %hide], [%c2, %show]
  %hit = icmp ne i32 %cl, 0
  br i1 %hit, label %tog, label %aft

tog:
  %ns = xor i32 %st, 1
  store i32 %ns, i32* @show_hello
  br label %aft

aft:
  %cs = load i32, i32* @show_hello
  %do_show = icmp ne i32 %cs, 0
  br i1 %do_show, label %disp, label %close

disp:
  call void @igSpacing()
  %hm = getelementptr [7 x i8], [7 x i8]* @hello_msg, i64 0, i64 0
  %ts = call <2 x float> @igCalcTextSize(i8* %hm)
  %tw = extractelement <2 x float> %ts, i32 0
  %tc = fsub float %wwf, %tw
  %tx = fdiv float %tc, 2.0
  call void @igSetCursorPosX(float %tx)
  call void @igText(i8* %hm)
  br label %close

close:
  call void @igEnd()
  call void @igRender()
  
  %r = call float @load_f(i32* @f_0_2)
  %g = call float @load_f(i32* @f_0_3)
  %b = call float @load_f(i32* @f_0_5)
  %a = call float @load_f(i32* @f_1)
  call void @glClearColor(float %r, float %g, float %b, float %a)
  call void @glClear(i32 16384)
  
  call void @glViewport(i32 0, i32 0, i32 %fbW, i32 %fbH)
  
  %dd = call i8* @igGetDrawData()
  call void @_Z32ImGui_ImplOpenGL2_RenderDrawDataP10ImDrawData(i8* %dd)
  call void @glfwSwapBuffers(i8* %win)
  br label %loop

end:
  call void @_Z26ImGui_ImplOpenGL2_Shutdownv()
  call void @_Z23ImGui_ImplGlfw_Shutdownv()
  call void @igDestroyContext(i8* %ctx)
  call void @glfwDestroyWindow(i8* %win)
  br label %cleanup

cleanup:
  call void @glfwTerminate()
  ret i32 0
}
