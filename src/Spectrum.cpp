#include "Spectrum.hpp"

#include <QFile>
#include <QFileInfo>
#include <QDateTime>
#include <QDir>
#include <QCryptographicHash>
#include <QVector>
#include <QDebug>
#include <math.h>
#include <string.h>

#ifndef M_PI
#define M_PI 3.14159265358979323846
#endif

#include "third_party/minimp3_ex.h"
#include "third_party/dr_flac.h"

namespace {

const int N = 1024;            // FFT size
const quint32 CACHE_MAGIC = 0x56535031; // "VSP1"

// ---- tiny PCM source abstraction over minimp3 / dr_flac ----
class Source
{
public:
    virtual ~Source() {}
    virtual int rate() const = 0;
    virtual int channels() const = 0;
    // reads up to 'frames' interleaved int16 frames, returns frames read (0 = end)
    virtual int read(qint16 *buf, int frames) = 0;
};

class Mp3Source : public Source
{
public:
    Mp3Source() : m_ok(false) { memset(&m_dec, 0, sizeof(m_dec)); }
    ~Mp3Source() { if (m_ok) mp3dec_ex_close(&m_dec); }
    bool open(const uchar *data, qint64 size)
    {
        m_ok = mp3dec_ex_open_buf(&m_dec, data, size_t(size), MP3D_SEEK_TO_BYTE) == 0
               && m_dec.info.hz > 0 && m_dec.info.channels > 0;
        return m_ok;
    }
    int rate() const { return m_dec.info.hz; }
    int channels() const { return m_dec.info.channels; }
    int read(qint16 *buf, int frames)
    {
        size_t got = mp3dec_ex_read(&m_dec, (mp3d_sample_t *)buf, size_t(frames) * size_t(channels()));
        return int(got / size_t(channels()));
    }
private:
    mp3dec_ex_t m_dec;
    bool m_ok;
};

class FlacSource : public Source
{
public:
    FlacSource() : m_f(0) {}
    ~FlacSource() { if (m_f) drflac_close(m_f); }
    bool open(const uchar *data, qint64 size)
    {
        m_f = drflac_open_memory(data, size_t(size), 0);
        return m_f != 0 && m_f->sampleRate > 0 && m_f->channels > 0;
    }
    int rate() const { return int(m_f->sampleRate); }
    int channels() const { return int(m_f->channels); }
    int read(qint16 *buf, int frames)
    {
        return int(drflac_read_pcm_frames_s16(m_f, drflac_uint64(frames), (drflac_int16 *)buf));
    }
private:
    drflac *m_f;
};

// in-place iterative radix-2 FFT
void fft(float *re, float *im, int n)
{
    for (int i = 1, j = 0; i < n; ++i) {
        int bit = n >> 1;
        for (; j & bit; bit >>= 1) j ^= bit;
        j ^= bit;
        if (i < j) {
            float t = re[i]; re[i] = re[j]; re[j] = t;
            t = im[i]; im[i] = im[j]; im[j] = t;
        }
    }
    for (int len = 2; len <= n; len <<= 1) {
        double ang = -2.0 * M_PI / len;
        float wr = float(cos(ang)), wi = float(sin(ang));
        for (int i = 0; i < n; i += len) {
            float cr = 1.0f, ci = 0.0f;
            for (int k = 0; k < len / 2; ++k) {
                int a = i + k, b = i + k + len / 2;
                float xr = re[b] * cr - im[b] * ci;
                float xi = re[b] * ci + im[b] * cr;
                re[b] = re[a] - xr; im[b] = im[a] - xi;
                re[a] += xr; im[a] += xi;
                float ncr = cr * wr - ci * wi;
                ci = cr * wi + ci * wr;
                cr = ncr;
            }
        }
    }
}

} // namespace

Spectrum::Spectrum(QObject *parent)
    : QThread(parent)
    , m_abort(false)
{
    setStackSize(1024 * 1024);   // minimp3 keeps a large scratch buffer on the stack
}

Spectrum::~Spectrum()
{
    cancel();
}

bool Spectrum::canAnalyze(const QString &path)
{
    const QString s = QFileInfo(path).suffix().toLower();
    return s == "mp3" || s == "flac";
}

void Spectrum::cancel()
{
    if (isRunning()) {
        m_abort = true;
        wait();
    }
    m_abort = false;
}

void Spectrum::analyze(const QString &path)
{
    cancel();
    m_path = path;
    start(QThread::LowPriority);
}

QString Spectrum::cachePath(const QString &path) const
{
    QFileInfo fi(path);
    QByteArray key = path.toUtf8() + '|' + QByteArray::number(fi.size()) + '|'
                     + QByteArray::number(qint64(fi.lastModified().toTime_t()));
    QString dir = QDir::homePath() + "/spectrum";
    QDir().mkpath(dir);
    return dir + "/" + QString::fromLatin1(QCryptographicHash::hash(key, QCryptographicHash::Md5).toHex()) + ".bin";
}

void Spectrum::run()
{
    const QString path = m_path;
    QByteArray data;

    // cache hit?
    const QString cp = cachePath(path);
    QFile cf(cp);
    if (cf.open(QIODevice::ReadOnly)) {
        QByteArray all = cf.readAll();
        cf.close();
        if (all.size() > 8) {
            quint32 magic = 0;
            memcpy(&magic, all.constData(), 4);
            if (magic == CACHE_MAGIC) data = all.mid(4);
        }
    }

    if (data.isEmpty() && !m_abort) {
        data = compute(path);
        if (!data.isEmpty() && !m_abort) {
            QFile out(cp);
            if (out.open(QIODevice::WriteOnly)) {
                out.write((const char *)&CACHE_MAGIC, 4);
                out.write(data);
                out.close();
            }
        }
    }
    if (!m_abort) {
        qDebug() << "[Spectrum]" << (data.isEmpty() ? "failed" : "ready") << data.size() / BANDS << "frames";
        emit analyzed(path, data);
    }
}

QByteArray Spectrum::compute(const QString &path)
{
    QFile f(path);
    if (!f.open(QIODevice::ReadOnly)) return QByteArray();
    const qint64 size = f.size();
    uchar *mem = f.map(0, size);
    if (!mem) return QByteArray();

    Source *src = 0;
    const QString suffix = QFileInfo(path).suffix().toLower();
    if (suffix == "mp3") {
        Mp3Source *m = new Mp3Source;
        if (m->open(mem, size)) src = m; else delete m;
    } else if (suffix == "flac") {
        FlacSource *fl = new FlacSource;
        if (fl->open(mem, size)) src = fl; else delete fl;
    }
    if (!src) { f.unmap(mem); return QByteArray(); }

    const int rate = src->rate();
    const int ch = src->channels();
    const int hop = rate / FPS;                     // samples per output frame
    QVector<qint16> pcm(qMax(hop, N) * ch);
    float window[N], re[N], im[N];
    for (int i = 0; i < N; ++i) window[i] = float(0.5 - 0.5 * cos(2.0 * M_PI * i / (N - 1)));

    // band edges (log spaced 60 Hz .. 16 kHz) as FFT bin ranges
    int lo[BANDS], hi[BANDS];
    const double fmin = 60.0, fmax = qMin(16000.0, rate / 2.0 - 1.0);
    for (int b = 0; b < BANDS; ++b) {
        double f0 = fmin * pow(fmax / fmin, double(b) / BANDS);
        double f1 = fmin * pow(fmax / fmin, double(b + 1) / BANDS);
        lo[b] = qBound(1, int(f0 * N / rate), N / 2 - 1);
        hi[b] = qBound(lo[b], int(f1 * N / rate), N / 2 - 1);
    }

    QVector<float> db;                               // frames * BANDS, in dB
    db.reserve(BANDS * FPS * 300);
    while (!m_abort) {
        int got = src->read(pcm.data(), hop);
        if (got <= 0) break;
        int n = qMin(got, N);
        for (int i = 0; i < N; ++i) {
            float s = 0.0f;
            if (i < n) {
                int acc = 0;
                for (int c = 0; c < ch; ++c) acc += pcm[i * ch + c];
                s = float(acc) / (32768.0f * ch);
            }
            re[i] = s * window[i];
            im[i] = 0.0f;
        }
        fft(re, im, N);
        for (int b = 0; b < BANDS; ++b) {
            float m = 0.0f;
            for (int k = lo[b]; k <= hi[b]; ++k) {
                float p = re[k] * re[k] + im[k] * im[k];
                if (p > m) m = p;
            }
            db.append(float(10.0 * log10(double(m) + 1e-12)));
        }
    }
    delete src;
    f.unmap(mem);
    f.close();
    if (m_abort) return QByteArray();

    const int frames = db.size() / BANDS;
    if (frames < 2) return QByteArray();

    // normalise each band to its own loud level (95th percentile) with a 36 dB range,
    // so quiet treble bands still move.
    QByteArray out(frames * BANDS, 0);
    QVector<float> col(frames);
    for (int b = 0; b < BANDS; ++b) {
        for (int i = 0; i < frames; ++i) col[i] = db[i * BANDS + b];
        QVector<float> sorted = col;
        qSort(sorted);
        float top = sorted[qMin(frames - 1, int(frames * 0.95))];
        float floor = top - 36.0f;
        for (int i = 0; i < frames; ++i) {
            float v = (col[i] - floor) / 36.0f;
            v = qBound(0.0f, v, 1.0f);
            out[i * BANDS + b] = char(quint8(v * 255.0f + 0.5f));
        }
    }
    return out;
}
