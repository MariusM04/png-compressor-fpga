import numpy as np
import scipy.fftpack

block = np.array([
 [  162,   162,   162,   161,   162,   157,   163,   161],
 [  162,   162,   162,   161,   162,   157,   163,   161],
 [  162,   162,   162,   161,   162,   157,   163,   161],
 [  162,   162,   162,   161,   162,   157,   163,   161],
 [  162,   162,   162,   161,   162,   157,   163,   161],
 [  164,   164,   158,   155,   161,   159,   159,   160],
 [  160,   160,   163,   158,   160,   162,   159,   156],
 [  159,   159,   155,   157,   158,   159,   156,   157]
]) - 128

dct1 = scipy.fftpack.dct(block, axis=0, norm='ortho')
dct2 = scipy.fftpack.dct(dct1, axis=1, norm='ortho')
print("Software:")
print(np.round(dct2).astype(int))
