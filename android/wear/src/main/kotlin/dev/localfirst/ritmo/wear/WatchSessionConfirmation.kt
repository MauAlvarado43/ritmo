package dev.localfirst.ritmo.wear

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.wear.compose.material.*

/** Confirmation actions precede secondary options and respect the round inset. */
@Composable internal fun WatchSessionConfirmation(
    title:String,note:String,confirmLabel:String,busy:Boolean,
    confirm:()->Unit,cancel:()->Unit,discard:(()->Unit)?=null,
) {
    BoxWithConstraints(Modifier.fillMaxSize().background(Color(0xFF120F1C))) {
        Column(Modifier.fillMaxWidth().verticalScroll(rememberScrollState()).heightIn(min=maxHeight)
            .padding(horizontal=28.dp,vertical=18.dp),horizontalAlignment=Alignment.CenterHorizontally) {
            Text(title,fontSize=17.sp,textAlign=TextAlign.Center)
            Spacer(Modifier.height(6.dp))
            Text(note,fontSize=11.sp,color=Color(0xFFAAA3BA),textAlign=TextAlign.Center)
            Spacer(Modifier.height(12.dp))
            Chip(onClick=confirm,enabled=!busy,modifier=Modifier.fillMaxWidth().heightIn(min=48.dp),shape=RoundedCornerShape(16.dp),
                colors=ChipDefaults.secondaryChipColors(backgroundColor=Color(0xFF422928)),
                label={Text(confirmLabel,fontSize=12.sp,color=finishInk,textAlign=TextAlign.Center,modifier=Modifier.fillMaxWidth())})
            Spacer(Modifier.height(10.dp))
            Chip(onClick=cancel,enabled=!busy,modifier=Modifier.fillMaxWidth().heightIn(min=48.dp),shape=RoundedCornerShape(16.dp),
                colors=ChipDefaults.secondaryChipColors(backgroundColor=Color(0xFF211A31)),
                label={Text("Continuar sesión",fontSize=12.sp,textAlign=TextAlign.Center,modifier=Modifier.fillMaxWidth())})
            if(discard!=null){
                Spacer(Modifier.height(12.dp))
                Box(Modifier.fillMaxWidth().heightIn(min=48.dp).clickable(enabled=!busy,onClick=discard),contentAlignment=Alignment.Center){Text("Descartar sesión",fontSize=11.sp,color=Color(0xFFAAA3BA))}
            }
        }
    }
}
