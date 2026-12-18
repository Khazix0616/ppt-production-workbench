param(
 [Parameter(Mandatory)][string]$Core,
 [Parameter(Mandatory)][string]$Assets,
 [Parameter(Mandatory)][string]$OutputPath
)
$ErrorActionPreference='Stop'
$dest=[IO.Path]::GetFullPath($OutputPath)
if([IO.Path]::GetExtension($dest) -ne '.pptx' -or (Test-Path -LiteralPath $dest)){throw 'Choose a new PPTX filename'}
$rows=@()
foreach($query in @('S12 black-gold fabric','S13 static gold light')){
 $r=python -I -B "$PSScriptRoot/adapter.py" $Core $Assets $query
 if($LASTEXITCODE -ne 0){throw 'Asset verification failed'}
 $rows+=($r|ConvertFrom-Json)
}
$app=New-Object -ComObject PowerPoint.Application
$doc=$app.Presentations.Add(0)
try{
 $doc.PageSetup.SlideWidth=960
 $doc.PageSetup.SlideHeight=540
 for($i=0;$i -lt 2;$i++){
  $asset=$rows[$i]
  if((Get-FileHash -LiteralPath $asset.file).Hash -ne $asset.hash){throw 'Asset changed'}
  $slide=$doc.Slides.Add(($i+1),12)
  $bg=$slide.Shapes.AddPicture($asset.file,0,-1,0,0,960,540)
  $bg.Name=$asset.example
  $title=@('Light on cloth','Light in the air')[$i]
  $body=@('The folds catch bands of light.','The glow fades toward the right.')[$i]
  foreach($role in 'Title','Body'){
   $box=$slide.Shapes.AddTextbox(1,445,$(if($role -eq 'Title'){187}else{269}),485,75)
   $box.Name=$role
   $range=$box.TextFrame.TextRange
   $range.Text=$(if($role -eq 'Title'){$title}else{$body})
   $range.Font.Name='Arial'
   $range.Font.Size=$(if($role -eq 'Title'){43}else{20})
   $range.Font.Bold=$(if($role -eq 'Title'){-1}else{0})
   $range.Font.Color.RGB=16777215
   if($role -eq 'Body'){$effect=$slide.TimeLine.MainSequence.AddEffect($box,10,0,1);$effect.Timing.Duration=0.5}
  }
  $slide.SlideShowTransition.EntryEffect=1793
  $slide.SlideShowTransition.AdvanceOnClick=-1
  $slide.NotesPage.Shapes.Placeholders(2).TextFrame.TextRange.Text="Artwork by Khazix0616, CC BY 4.0 https://creativecommons.org/licenses/by/4.0/ https://github.com/Khazix0616/visual-reverse-engineering $($asset.example) $($asset.hash)"
 }
 $doc.SaveAs($dest,24)
}finally{$doc.Saved=-1;$doc.Close()}
$check=$app.Presentations.Open($dest,-1,0,0)
try{
 if($check.Slides.Count -ne 2){throw 'Slide count'}
 foreach($i in 1,2){
  $slide=$check.Slides($i)
  if($slide.TimeLine.MainSequence.Count -ne 1 -or !$slide.Shapes.Item('Title').TextFrame.HasText){throw 'Lost animation or editable title'}
  $slide.Export("$dest.$i.png",'PNG',1280,720)
 }
}finally{$check.Close()}
Get-FileHash -LiteralPath $dest
