import urllib.request
url = "https://raw.githubusercontent.com/python-pillow/Pillow/main/src/libImaging/JpegEncode.c"
req = urllib.request.Request(url)
print('zig-zag' in str(urllib.request.urlopen(req).read()).lower())
