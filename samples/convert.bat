for %%f in (*.wav) do ffmpeg -v quiet -y -i "%%~nf.wav" -f u8 -c:a pcm_u8 "%%~nf.raw"

pause