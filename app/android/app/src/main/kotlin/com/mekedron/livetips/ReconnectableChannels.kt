package com.mekedron.livetips

import io.grpc.ForwardingChannelBuilder
import io.grpc.ManagedChannel
import io.grpc.ManagedChannelBuilder
import io.grpc.ManagedChannelProvider
import io.grpc.ManagedChannelRegistry
import io.grpc.okhttp.OkHttpChannelBuilder
import java.lang.ref.WeakReference
import java.net.InetSocketAddress
import java.net.SocketAddress

/**
 * Builds the connections below Firestore as gRPC itself does, and remembers
 * them, so that [reconnect] can end their wait after an outage. That wait grows
 * to two minutes. gRPC has a call to end it, and Firestore does not offer it.
 */
object ReconnectableChannels : ManagedChannelProvider() {
    private val channels = mutableListOf<WeakReference<ManagedChannel>>()

    /** Has to run before Firestore is first used. */
    fun register() = ManagedChannelRegistry.getDefaultRegistry().register(this)

    fun reconnect() = synchronized(channels) {
        channels.removeAll { it.get()?.isShutdown ?: true }
        channels.forEach { it.get()?.resetConnectBackoff() }
    }

    override fun isAvailable() = true

    /** The highest there is: gRPC's own has 8. */
    override fun priority() = 10

    override fun builderForAddress(name: String, port: Int): ManagedChannelBuilder<*> =
        Builder(OkHttpChannelBuilder.forAddress(name, port))

    override fun builderForTarget(target: String): ManagedChannelBuilder<*> =
        Builder(OkHttpChannelBuilder.forTarget(target))

    override fun getSupportedSocketAddressTypes(): Collection<Class<out SocketAddress>> =
        listOf(InetSocketAddress::class.java)

    private class Builder(private val own: ManagedChannelBuilder<*>) :
        ForwardingChannelBuilder<Builder>() {
        override fun delegate() = own

        override fun build(): ManagedChannel = super.build().also {
            synchronized(channels) { channels.add(WeakReference(it)) }
        }
    }
}
