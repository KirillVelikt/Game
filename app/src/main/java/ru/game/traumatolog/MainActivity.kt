package ru.game.traumatolog

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp

private val Night = Color(0xFF0B1220)
private val Panel = Color(0xFF151F30)
private val Cyan = Color(0xFF57D9E8)
private val Muted = Color(0xFF9BAFC4)

private data class CaseData(val title:String,val patient:String,val complaint:String,val options:List<String>,val answer:Int,val note:String)
private val cases = listOf(
 CaseData("Дежурный случай №01","Артём, 24 года","Боль в запястье после падения на вытянутую руку.",listOf("Ушиб","Перелом дистального отдела лучевой кости","Вывих плеча"),1,"В учебном сценарии отмечена область дистального отдела лучевой кости."),
 CaseData("Дежурный случай №02","Мария, 36 лет","Боль и отёк голеностопа после подворачивания ноги.",listOf("Перелом лодыжки","Перелом ключицы","Повреждение кисти"),0,"Игровой случай посвящён области лодыжки."),
 CaseData("Дежурный случай №03","Илья, 17 лет","Боль в локте после спортивной тренировки.",listOf("Перелом пяточной кости","Перелом плеча","Повреждение области локтя"),2,"Учебный сценарий рассматривает область локтевого сустава.")
)

class MainActivity:ComponentActivity(){
 override fun onCreate(savedInstanceState:Bundle?){super.onCreate(savedInstanceState);setContent{GameApp()}}
}

@Composable fun GameApp(){
 var page by remember{mutableStateOf("home")}
 var idx by remember{mutableIntStateOf(0)}
 var choice by remember{mutableIntStateOf(-1)}
 var xp by remember{mutableIntStateOf(0)}
 var feedback by remember{mutableStateOf("")}
 val c=cases[idx]
 MaterialTheme(colorScheme=darkColorScheme(primary=Cyan,background=Night,surface=Panel,onSurface=Color.White)){
  Surface(Modifier.fillMaxSize(),color=Night){
   Column(Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(20.dp),verticalArrangement=Arrangement.spacedBy(14.dp)){
    Row(Modifier.fillMaxWidth(),verticalAlignment=Alignment.CenterVertically){
     Column(Modifier.weight(1f)){Text("TRAUMATOLOGY / XRAY",color=Cyan,fontSize=11.sp,fontWeight=FontWeight.Bold);Text("Травматолог: Рентген",fontSize=24.sp,fontWeight=FontWeight.Bold)}
     Text("XP $xp",color=Cyan,fontWeight=FontWeight.Bold)
    }
    when(page){
     "home"->{
      Text("Симулятор работы врача травматологического отделения",color=Muted)
      Xray()
      Button(onClick={page="case";choice=-1;feedback=""},modifier=Modifier.fillMaxWidth()){Text("Начать дежурство")}
      OutlinedButton(onClick={page="career"},modifier=Modifier.fillMaxWidth()){Text("Карьера и прогресс")}
      Info("Учебная версия","Пациенты и изображения вымышлены. Игра не является медицинской рекомендацией.")
     }
     "case"->{
      Text(c.title,color=Cyan,fontWeight=FontWeight.Bold)
      Info(c.patient,c.complaint)
      Text("Учебный снимок",fontWeight=FontWeight.Bold);Xray()
      Text("Выбери игровой диагноз",fontWeight=FontWeight.Bold)
      c.options.forEachIndexed{n,opt->
       Row(Modifier.fillMaxWidth().background(if(choice==n)Color(0xFF20384A) else Panel,RoundedCornerShape(14.dp)).clickable{choice=n;feedback=""}.padding(12.dp),verticalAlignment=Alignment.CenterVertically){
        RadioButton(selected=choice==n,onClick={choice=n;feedback=""});Text(opt,Modifier.padding(start=8.dp))
       }
      }
      if(feedback.isNotBlank())Info("Разбор случая",feedback)
      Button(onClick={if(choice==c.answer){xp+=100;feedback="Верно! +100 XP. "+c.note}else{feedback="В этом сценарии ответ: "+c.options[c.answer]+". "+c.note}},enabled=choice>=0,modifier=Modifier.fillMaxWidth()){Text("Проверить диагноз")}
      OutlinedButton(onClick={idx=(idx+1)%cases.size;choice=-1;feedback=""},modifier=Modifier.fillMaxWidth()){Text("Следующий пациент")}
      TextButton(onClick={page="home"}){Text("На главную")}
     }
     else->{
      Info("Молодой специалист","Опыт: $xp XP\nПройдено учебных случаев: ${xp/100}\nОткрыто отделение: приёмное и рентген-кабинет")
      Text("Дополнительные главы и игровые механики появятся в следующих версиях.",color=Muted)
      Button(onClick={page="home"}){Text("Назад")}
     }
    }
    Text("DEMO BUILD • офлайн • версия 0.1.0",color=Muted,fontSize=11.sp)
   }
  }
 }
}

@Composable private fun Info(title:String,body:String){
 Column(Modifier.fillMaxWidth().background(Panel,RoundedCornerShape(18.dp)).padding(16.dp),verticalArrangement=Arrangement.spacedBy(6.dp)){
  Text(title,color=Cyan,fontWeight=FontWeight.Bold);Text(body,color=Color(0xFFE4ECF5),lineHeight=21.sp)
 }
}
@Composable private fun Xray(){
 Column(Modifier.fillMaxWidth().background(Color(0xFF070B12),RoundedCornerShape(18.dp)).padding(14.dp),verticalArrangement=Arrangement.spacedBy(8.dp)){
  Row(Modifier.fillMaxWidth(),horizontalArrangement=Arrangement.SpaceBetween){Text("XR / СИМУЛЯЦИЯ",color=Cyan,fontSize=11.sp,fontWeight=FontWeight.Bold);Text("AP • учебный",color=Muted,fontSize=11.sp)}
  Canvas(Modifier.fillMaxWidth().height(210.dp)){
   val bone=Color(0xFFDCE8E8);val x=size.width/2
   drawLine(bone.copy(alpha=.8f),Offset(x-40,10f),Offset(x-10,size.height-15),19f)
   drawLine(bone.copy(alpha=.8f),Offset(x+30,10f),Offset(x+7,size.height-15),17f)
   drawLine(Color(0xFF718B98),Offset(x-22,size.height*.52f),Offset(x+24,size.height*.47f),4f)
  }
  Text("Схематичный игровой рисунок, не клинический рентген.",color=Muted,fontSize=11.sp)
 }
}
